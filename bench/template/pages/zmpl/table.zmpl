<!DOCTYPE html><html><head><title>{{$.title}}</title></head><body><h1>{{$.title}}</h1><table>
@for ($.rows) |row| {
<tr><td>{{row.id}}</td><td>{{row.name}}</td><td><a href="/people/{{row.slug}}">{{row.slug}}</a></td><td>{{row.note}}</td></tr>
}
</table></body></html>
