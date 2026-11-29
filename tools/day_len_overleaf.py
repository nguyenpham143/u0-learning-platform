"""Đẩy bản LaTeX trong btl1/report/overleaf/ lên dự án Overleaf của nhóm, chỉ thêm hoặc cập nhật, không bao giờ xóa.

Chạy từ gốc repo bằng Python của công cụ ols (cài bằng uv tool, xem README):
  ~/.local/share/uv/tools/overleaf-sync/bin/python tools/day_len_overleaf.py --thu   chỉ in kế hoạch, không tải gì
  ~/.local/share/uv/tools/overleaf-sync/bin/python tools/day_len_overleaf.py         tải lên thật

Cần đăng nhập một lần trước (người dùng tự gõ mật khẩu trong cửa sổ hiện ra):
  ols login --path ~/.config/overleaf-sync/btl1.olauth

Không dùng lệnh `ols -l` của công cụ vì nó hỏi xóa từng file có trên Overleaf mà máy không có
(main.tex, content_updated.tex, ảnh của nhóm). Script này chỉ đụng tới các file .tex, .png và .pdf
nằm trong btl1/report/overleaf/. Mỗi file đã đẩy được ghi mã băm vào .da-day.json; nếu bản trên
Overleaf khác cả bản ở máy lẫn bản đẩy lần trước, nghĩa là có người sửa thẳng trên Overleaf,
script không ghi đè mà lưu bản đó vào btl1/report/overleaf-tu-overleaf/ để so.
"""
import argparse
import hashlib
import io
import json
import os
import pickle
import sys
import uuid
import zipfile
from pathlib import Path

import requests as reqs
from olsync.olclient import UPLOAD_URL, OverleafClient

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "btl1/report/overleaf"
CONFLICTS = ROOT / "btl1/report/overleaf-tu-overleaf"
LEDGER = SRC / ".da-day.json"
COOKIE = Path.home() / ".config/overleaf-sync/btl1.olauth"
PROJECT = "CO2014_Assignment1_Group5"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def upload(client, project_id, infos, rel, fh):
    """Tải một file lên đúng thư mục. Không dùng OverleafClient.upload_file vì nó gửi cả đường dẫn
    (BTL/content_updated.tex) làm tên file và Overleaf trả 422 invalid_filename."""
    *dirs, name = rel.split("/")
    folder = infos["rootFolder"][0]
    for d in dirs:
        found = next((f for f in folder["folders"] if f["name"].lower() == d.lower()), None)
        if found is None:
            found = client.create_folder(project_id, folder["_id"], d)
            folder["folders"].append(found)
        folder = found
    params = {"folder_id": folder["_id"], "_csrf": client._csrf, "qquuid": str(uuid.uuid4()),
              "qqfilename": name, "qqtotalfilesize": os.fstat(fh.fileno()).st_size}
    r = reqs.post(UPLOAD_URL.format(project_id), cookies=client._cookie, params=params,
                  files={"name": (None, name), "qqfile": (name, fh)})
    if r.status_code != 200:
        print(f"    {rel}: Overleaf trả {r.status_code} {r.text[:200]}")


def remote_snapshot(client, project_id, tries=3):
    # Tải zip cả dự án khá chậm (khoảng 10 MB trong 2 phút) và đôi khi đứt giữa chừng, nên thử lại.
    for i in range(tries):
        try:
            z = zipfile.ZipFile(io.BytesIO(client.download_project(project_id)))
            return {n: z.read(n) for n in z.namelist() if not n.endswith("/")}
        except (reqs.exceptions.RequestException, zipfile.BadZipFile) as e:
            if i == tries - 1:
                raise
            print(f"Tải dự án lần {i + 1} lỗi ({type(e).__name__}), thử lại")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--thu", action="store_true", help="chỉ in kế hoạch, không tải lên")
    args = ap.parse_args()

    if not COOKIE.exists():
        sys.exit(f"Chưa đăng nhập. Chạy: ols login --path {COOKIE}")
    store = pickle.loads(COOKIE.read_bytes())
    client = OverleafClient(store["cookie"], store["csrf"])

    project = client.get_project(PROJECT)
    if project is None:
        names = sorted(p["name"] for p in client.all_projects())
        sys.exit(f"Không thấy dự án {PROJECT}. Các dự án tài khoản này thấy được: {names}")
    remote = remote_snapshot(client, project["id"])
    ledger = json.loads(LEDGER.read_text()) if LEDGER.exists() else {}

    files = sorted(p for p in SRC.rglob("*") if p.is_file() and p.suffix in (".tex", ".png", ".pdf"))
    new, update, same, conflict = [], [], [], []
    for f in files:
        rel = f.relative_to(SRC).as_posix()
        h = sha(f.read_bytes())
        if rel not in remote:
            new.append(rel)
        elif sha(remote[rel]) == h:
            same.append(rel)
            ledger[rel] = h
        elif ledger.get(rel) == sha(remote[rel]):
            update.append(rel)
        else:
            conflict.append(rel)

    print(f"Dự án {PROJECT}: {len(remote)} file trên Overleaf, {len(files)} file ở máy")
    for label, group in (("Thêm mới", new), ("Cập nhật", update), ("Đã khớp, bỏ qua", same),
                         ("Có người sửa trên Overleaf, không ghi đè", conflict)):
        print(f"{label}: {len(group)}")
        for rel in group if label != "Đã khớp, bỏ qua" else []:
            print(f"    {rel}")

    for rel in conflict:
        out = CONFLICTS / rel
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_bytes(remote[rel])
    if conflict:
        print(f"Bản trên Overleaf của các file xung đột được lưu ở {CONFLICTS.relative_to(ROOT)}/ để so")

    if args.thu:
        print("Chế độ thử: không tải gì lên.")
        return 1 if conflict else 0

    infos = client.get_project_infos(project["id"]) if new or update else None
    failed = []
    for rel in new + update:
        with open(SRC / rel, "rb") as fh:
            upload(client, project["id"], infos, rel, fh)

    # Kiểm lại bằng cách tải dự án về lần nữa thay vì tin mã trả về của upload_file.
    if new or update:
        after = remote_snapshot(client, project["id"])
        for rel in new + update:
            h = sha((SRC / rel).read_bytes())
            if rel in after and sha(after[rel]) == h:
                ledger[rel] = h
            else:
                failed.append(rel)
    LEDGER.write_text(json.dumps(ledger, indent=1, sort_keys=True) + "\n")

    print(f"Đã đẩy và kiểm lại: {len(new) + len(update) - len(failed)} file")
    if failed:
        print("Không thấy trên Overleaf sau khi đẩy:")
        for rel in failed:
            print(f"    {rel}")
    return 1 if failed or conflict else 0


if __name__ == "__main__":
    sys.exit(main())
