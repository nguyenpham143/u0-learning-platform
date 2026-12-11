// Shows an ApiError as the server wrote it. For SQL Server errors the code is the error
// number (51002, 2627 and so on), which helps when the demo explains which rule fired.
import { Alert } from 'antd';

export default function ErrorAlert({ error, style }) {
  if (!error) return null;
  return (
    <Alert
      type="error"
      showIcon
      title={error.message}
      description={error.code === undefined ? undefined : `Code: ${error.code}`}
      style={style}
    />
  );
}
