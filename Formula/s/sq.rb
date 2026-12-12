class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.56.1.tar.gz"
  sha256 "17e11b3de08f5f8fe6b0bdaaa33782e2a6ad64d5ac8c7df25506d47d27fa9165"
  license "MIT"

  bottle do
    manifest_sha256 "de324ae1735401040ec4df403c143e3090eb94d01166ce1b4d6d8cc10f05d2aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a55daa348d10e81e6ab3d1e2f982a1e0712ca138e75d91dc2abc951385c5181"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b52d8579df5c44158fe2cfa8e1182c1939ed94b19c8c486bd1461827c206966"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4272386ecd8943b1dc8d272985c9cd1d4ea17f791bd643bf6c17505ef523937"
    sha256 cellar: :any,                 arm64_linux:       "d79f71b6db937ec1f0ce9bbc308fdaa251a4b8e8cfc2f758d20403a6e5797a9e"
    sha256 cellar: :any,                 x86_64_linux:      "12c7118785a2101739be7648da7bda3f0bb631c349fc886bcc3f68a3cb5cbbff"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :test

  conflicts_with "sequoia-sq", "squirrel-lang", because: "both install `sq` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    pkg = "github.com/neilotoole/sq/cli/buildinfo"
    ldflags = %W[
      -X #{pkg}.Version=v#{version}
      -X #{pkg}.Commit=RELEASE
      -X #{pkg}.Timestamp=#{time.iso8601}
    ]
    tags = %w[
      netgo sqlite_vtable sqlite_stat4 sqlite_fts5 sqlite_introspect
      sqlite_json sqlite_math_functions
    ]
    system "go", "build", *std_go_args(ldflags:, tags:)

    generate_completions_from_executable(bin/"sq", shell_parameter_format: :cobra)
    (man1/"sq.1").write Utils.safe_popen_read(bin/"sq", "man")
  end

  test do
    test_sql = <<~SQL
      create table t(a text, b integer);
      insert into t values ('hello',1),('there',42);
    SQL
    pipe_output("sqlite3 test.db", test_sql, 0)
    out1 = shell_output("#{bin}/sq add --active --handle @tst test.db")
    assert_equal %w[@tst sqlite3 test.db], out1.strip.split(/\s+/)
    out2 = shell_output("#{bin}/sq '@tst.t | .b' 2>&1")
    assert_equal %w[b 1 42], out2.strip.split("\n")
  end
end
