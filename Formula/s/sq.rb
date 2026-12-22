class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.58.2.tar.gz"
  sha256 "8194de93b8034952fc9ed83ed7c33419aeef3f130c7da05c7bbdec72657bde66"
  license "MIT"

  bottle do
    manifest_sha256 "3654bdd5fc116cdd6adad9d477d45d3db6f7cc9be6e4114e2df6fba02a944d3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "930b5a8cea5f6335fde086339cbecd3d21236a95aedb8fedb3e3414b5dda48d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4e2cfe6e2ef4b6c6b46e897f9e2de11d07f69f015b6a9c9a9ce56b5aab4e4d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f0cd01657a1e9d118146a386471dd2a82fbe7c6199d96b0d440a726164cd6d8a"
    sha256 cellar: :any,                 arm64_linux:       "b10ba0ce8a6494b4a93736de254b2fb4144e547a16d239957a1a1befe78cee9e"
    sha256 cellar: :any,                 x86_64_linux:      "22238dc96a331eef77ad505b3f9e1f282642b289af1a759e035351432fe8be3f"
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
