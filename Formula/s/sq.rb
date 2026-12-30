class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.61.0.tar.gz"
  sha256 "0dc165f8961bd39bbab3139e38fe660aa87d3fe0c44ee67ba09de8f63d83df04"
  license "MIT"

  bottle do
    manifest_sha256 "9891c47eb5948bcb1589cc0d0e5bc4cfb67e7414501de0ead78137b1221db512"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "400cd5768a4ad1bf80a8525d79b2ad62741a61949ab773ae9390f34286fe9952"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30eb50276844cae4e3f2cb139de77e2b85dd677c5fe1c3f42f28eb83b81af9ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "51ce67e52ce819cde21bfd99d4120a5d46ad9e730842fc35857ca73652b919c9"
    sha256 cellar: :any,                 arm64_linux:       "82fb18be386f190feabf7273bb016c85347a2796db08406cd29fde4ecc9c56a3"
    sha256 cellar: :any,                 x86_64_linux:      "76be4ff4f736c667d2e665961b22bac19a676a2b4059e91b0c2c69695bc48981"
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
