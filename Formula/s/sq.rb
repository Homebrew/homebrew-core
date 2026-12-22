class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.58.1.tar.gz"
  sha256 "6b7852f6e0b9224b0aa1d67df6e139f6a5c8a4eec9eab8e477f889f6378e6f0d"
  license "MIT"

  bottle do
    manifest_sha256 "fe6d3a0abb85f37e9edd8930e308112a757197dff3257c5936cfad75e77692a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "43852b2b9e4cc0c9d8c1524c05fb360a3515bbf56e3b9a262b12a5a22f778ad4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f40a68dca96b091e52d4ffc56e36df28414477c2f1c0585ac713e2be1f9ed380"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c85c1ae1948eae54c7b39b1048a8409f3f0e3faefc493fddec154ad3c746cc0"
    sha256 cellar: :any,                 arm64_linux:       "9abac3340e316a0e30a44aa4c9ea54b369445b2d0a499a5bdee5ae278a484066"
    sha256 cellar: :any,                 x86_64_linux:      "8a66ec639d9d529e22a1d63771f5b26adfde4012cd774c9217e44e03fe94f809"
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
