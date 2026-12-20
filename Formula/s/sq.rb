class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.57.0.tar.gz"
  sha256 "365c492999c71fe60f4bc80ff66994853221d1c96bc49034a890ccdbcb026977"
  license "MIT"

  bottle do
    manifest_sha256 "165ff04dd7a592fb78d2bd05a82ba9be47bba14fc951ebc8ff45df57c06b2bd8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b58e93017c0d91bed9c052af66603453bc5a50b900804dc6af205ef69160a618"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a873f1b6b3f5735db87e0f1db3d9360973eb76717e600d9c5da025d5dfd9ff2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef151678ef19de6a1a05bf6b96a7048b5c863ead00ad03710a125faf37afd44d"
    sha256 cellar: :any,                 arm64_linux:       "6bd55148792ded2356dd98c291533a398952a69dec1fcc37c58cb8c83e6f7f24"
    sha256 cellar: :any,                 x86_64_linux:      "d33b11e1e3b5256c629fd104deb597cf631aae0b17ee5b0ef774c0006b828e84"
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
