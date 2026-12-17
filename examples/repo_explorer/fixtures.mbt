///|
/// GitHub-shaped sample data for tests and for the loopback fixture server the
/// end-to-end scripts start (`tests/repo_explorer_fixture`): the same JSON the
/// real API returns for the fields the app reads, so no test needs the internet.

///|
/// A 16x8 PNG (left half red, right half blue): the owner's "avatar".
pub let fixture_avatar_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x10\x00\x00\x00\x08\x08\x02\x00\x00\x00\x7f\x14\xe8\xc0\x00\x00\x00\x16\x49\x44\x41\x54\x78\xda\x63\xf8\xcf\xc0\x80\x15\xe1\x10\xfe\xcf\x30\xaa\x81\x16\x1a\x00\xa5\x37\x7f\x81\x91\x9b\x35\x55\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
fn issue_json(
  number : Int32,
  title : String,
  state : String,
  comments : Int32,
  label : String,
  created : String,
  author : String,
) -> Json {
  let user : Map[String, Json] = Map([])
  user["login"] = Json::string(author)
  let lab : Map[String, Json] = Map([])
  lab["name"] = Json::string(label)
  let o : Map[String, Json] = Map([])
  o["number"] = Json::number(number.to_double())
  o["title"] = Json::string(title)
  o["state"] = Json::string(state)
  o["comments"] = Json::number(comments.to_double())
  o["created_at"] = Json::string(created)
  o["user"] = Json::object(user)
  o["labels"] = Json::array([Json::object(lab)])
  Json::object(o)
}

///|
/// The body of `GET /repos/{ref}` as GitHub sends it; the owner's avatar is
/// served by `base` itself so a loopback run needs no other host.
pub fn fixture_repo_json(base : String, repo_ref : String) -> String {
  let owner_login = match repo_ref.find("/") {
    Some(i) => repo_ref[:i].to_owned()
    None => repo_ref
  }
  let owner : Map[String, Json] = Map([])
  owner["login"] = Json::string(owner_login)
  owner["avatar_url"] = Json::string("\{base}/avatars/\{owner_login}.png")
  let license : Map[String, Json] = Map([])
  license["spdx_id"] = Json::string("Apache-2.0")
  let o : Map[String, Json] = Map([])
  o["full_name"] = Json::string(repo_ref)
  o["description"] = Json::string("A fixture repository for \{repo_ref}")
  o["stargazers_count"] = Json::number(1234.0)
  o["forks_count"] = Json::number(56.0)
  o["open_issues_count"] = Json::number(4.0)
  o["language"] = Json::string("MoonBit")
  o["license"] = Json::object(license)
  o["owner"] = Json::object(owner)
  o["html_url"] = Json::string("https://github.com/\{repo_ref}")
  Json::object(o).stringify()
}

///|
/// The body of `GET /repos/{ref}/issues?state=...&per_page=...`: open issues,
/// closed issues or both, newest first, with one pull request mixed in (as
/// GitHub does) that the app must not show.
pub fn fixture_issues_json(state : String, limit : Int32) -> String {
  let open_issues = [
    issue_json(
      14, "Crash when resizing the window", "open", 3, "bug", "2026-03-14T09:00:00Z",
      "ada",
    ),
    issue_json(
      12, "Add a dark mode toggle", "open", 7, "enhancement", "2026-03-12T10:30:00Z",
      "grace",
    ),
    issue_json(
      9, "Docs: describe the async bridge", "open", 1, "docs", "2026-03-02T08:15:00Z",
      "linus",
    ),
    issue_json(
      7, "Zebra striping for long lists", "open", 0, "ui", "2026-02-20T17:45:00Z",
      "ada",
    ),
  ]
  let closed = [
    issue_json(
      11, "Fix a typo in the README", "closed", 2, "docs", "2026-03-10T12:00:00Z",
      "grace",
    ),
    issue_json(
      8, "Support Windows on ARM", "closed", 5, "platform", "2026-02-25T11:20:00Z",
      "linus",
    ),
    issue_json(
      3, "Initial release checklist", "closed", 0, "meta", "2026-01-05T07:00:00Z",
      "ada",
    ),
  ]
  // a pull request: the issues endpoint lists them too, with a `pull_request` key
  let pr_marker : Map[String, Json] = Map([])
  pr_marker["url"] = Json::string("https://example.invalid/pull/13")
  let pr = match
    issue_json(
      13, "Add the sort menu", "open", 4, "enhancement", "2026-03-13T09:00:00Z",
      "ada",
    ) {
    Object(o) => {
      o["pull_request"] = Json::object(pr_marker)
      Json::object(o)
    }
    j => j
  }
  let all : Array[Json] = []
  if state == "open" || state == "all" {
    all.push(open_issues[0])
    all.push(open_issues[1])
    all.push(pr)
    all.push(open_issues[2])
    all.push(open_issues[3])
  }
  if state == "closed" || state == "all" {
    for c in closed {
      all.push(c)
    }
  }
  let page : Array[Json] = []
  for j in all {
    if page.length() < limit {
      page.push(j)
    }
  }
  Json::array(page).stringify()
}
