class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.56.1.tar.gz"
  sha256 "17e11b3de08f5f8fe6b0bdaaa33782e2a6ad64d5ac8c7df25506d47d27fa9165"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "ccc591afd979ed0e43d62cf6bee31c48920054c90325d4864d708c660c0c6265"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0ee31dac9c485b0c1f0cb7d79db9cb5ce1c968d9e8249f647fce980074ad6cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4da7cf7db33e33c312e0ce5a09ad1a6ebb75d0fb6dcce10fa80113734b6326e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd1d17fd4b19aa340566bb9043df1c21a5a80f6a9f9e42ee2b4baf9a50a54038"
    sha256 cellar: :any,                 arm64_linux:       "039d5ef133db364ca97b6e38831404ff2eb8458e1159aa6fc188963a04ce2836"
    sha256 cellar: :any,                 x86_64_linux:      "4026fecd108528f12fc47718a115f9d99cf04d0f3769e80b493c02dbbcd0a3ea"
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
