class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.59.0.tar.gz"
  sha256 "a8b924ac065b7fcc929947321b51e37ddde7f45d2a937417d8ccc4c43341265c"
  license "MIT"

  bottle do
    manifest_sha256 "3109738996085c2ee6b3b473b260c263557e38153f7cf439d14411d35c95c86c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21c9e47489078d3d70d1820779bc4897b519938dea12a4e4c0473d52c296c4c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b191a8cd2c7b298c0f2001aa672ab46aaf15e21ba701adc0809096332bcda3a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "127c817162edaa3bea5b3905429033e3edc52ac004513df8440f7b0dc8190f8a"
    sha256 cellar: :any,                 arm64_linux:       "edd03518ecf239196ccc06d3e9f73543cb9e3e5f504bf97118eba35091255302"
    sha256 cellar: :any,                 x86_64_linux:      "23cf3f0278a20b2cd0e4c81a3a2616573517eba2d9801c1950a5b96ba255ebb7"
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
      sqlite_vtable sqlite_stat4 sqlite_fts5 sqlite_introspect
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
