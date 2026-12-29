class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.60.1.tar.gz"
  sha256 "a81a2ac605d8d350ec802f6dae0f3a8abf7167ffba07e809ccb4556c6a75f5ee"
  license "MIT"

  bottle do
    manifest_sha256 "804b1e4790d6c5593d05088a13dc0b68a460006fd0ae9161351ffac4833c25e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "932bbcf0b547135033b103bdc56cd1492dae7974161feebe938d1f430ae65d0d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f5bcc07457966000124b9fb3c770a729d66bb4e9ab611b1eeae7f1064109b0ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80b0d63f5e991fd05ab4c0f74b2fccb054d872eab80b986c7a7a41ae5e716d4b"
    sha256 cellar: :any,                 arm64_linux:       "931f3936e5572eb5ced889341d24240ec922519d3aa604e90ffbf41ca6666c4f"
    sha256 cellar: :any,                 x86_64_linux:      "62aae3908847014a2341270f2760dd9dc0c5ab68355f4f5bef1a0c1285e2c429"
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
