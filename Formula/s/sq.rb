class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.56.0.tar.gz"
  sha256 "1833d415ba4c347c0c99fea6608c9fdc0c688e55017f3d70219e332f0fd8990b"
  license "MIT"

  bottle do
    manifest_sha256 "5bac10ca72f2bb3e8d279e715cfc7a04d305c2e0262c9e1d135551636d3a81a3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b0e1fc2b55588740a16ee9cd6a490a8045a12e2672c258ed00a4d2796c4f52c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ef7a17e72b5a7c700b828797362cbbcd531e50b685ec8242478fe19380aff0a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2cca4191d4afbd7a983bb6fee8234ca058084548a3cccb769699088a8cd89f73"
    sha256 cellar: :any,                 arm64_linux:       "59586af6d0f5aa5c603ef7395a170aa6bef7439c296074286150290bc06c6e95"
    sha256 cellar: :any,                 x86_64_linux:      "8414f95b726583cc0828b72b024efa2b7f8bb1020811d0c622154bc5151761fc"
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
