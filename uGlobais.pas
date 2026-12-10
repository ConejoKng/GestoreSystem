unit uGlobais;

interface
function SQLWhereAnd(const SQL: string): string;

implementation
uses
  System.SysUtils;

function SQLWhereAnd(const SQL: string): string;
begin
  if Pos('WHERE', UpperCase(SQL)) > 0 then
  begin
    Result := SQL + ' AND '
  end
  else
    Result := SQL + ' WHERE ';

end;

end.
