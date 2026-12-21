class Msgvault < Formula
  desc "Archive a lifetime of email and chat with offline search and analytics"
  homepage "https://github.com/kenn-io/msgvault"
  url "https://github.com/kenn-io/msgvault/archive/refs/tags/v0.28.0.tar.gz"
  sha256 "b23779a4df0f56fd1a311a84280649618dcfb0e81037ddf4920985d362b3f7b7"
  license "MIT"
  head "https://github.com/kenn-io/msgvault.git", branch: "main"

  bottle do
    manifest_sha256 "86f0989953d6c09bb1964eebdff06f40b178cf9375c174ff0da584018f8a14cc"
    sha256 cellar: :any, arm64_golden_gate: "4a568842a745e47c727ca9feea59b9400316c60ccb4229e7f0472f460e7ad7d4"
    sha256 cellar: :any, arm64_tahoe:       "0ac8976dc0b9d7b88786488d4f83708c960559a3b79741981d4fed42983f2920"
    sha256 cellar: :any, arm64_sequoia:     "ccb1decd38bba3657fd4debfd9a91f7c89989710829c7eb45631f90ef06ccd99"
    sha256 cellar: :any, arm64_linux:       "264d2d64cfe87fd938c84358473fb1b7e5ac14e94acc35457607b771232372eb"
    sha256 cellar: :any, x86_64_linux:      "2465b1ac3774d0bc0e8c0fbb81925f519cb2b0bba43b85b2a8bb7d05dcdc508a"
  end

  depends_on "bun" => :build
  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "duckdb"

  uses_from_macos "sqlite" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    system "make", "web-install"
  end

  def install
    system "make", "web-embed"

    ENV["CGO_ENABLED"] = "1"
    # DuckDB is linked dynamically against this formula via the duckdb_use_lib
    # tag, rather than the duckdb-go bindings' vendored static library.
    ENV.append "CGO_LDFLAGS", "-L#{formula_opt_lib("duckdb")}"
    # sqlite-vec's CGo binding #includes <sqlite3.h>; macOS provides it in the
    # SDK, while Linux needs Homebrew's sqlite headers.
    ENV.append "CGO_CFLAGS", "-I#{formula_opt_include("sqlite")}" if OS.linux?

    # As in `make homebrew`, make msgvault update defer to brew upgrade.
    ldflags = %W[
      -X go.kenn.io/msgvault/cmd/msgvault/cmd.Version=#{version}
      -X go.kenn.io/msgvault/cmd/msgvault/cmd.Distribution=homebrew
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "fts5 sqlite_vec duckdb_use_lib"), "./cmd/msgvault"
  end

  test do
    ENV["MSGVAULT_HOME"] = testpath
    output = shell_output("#{bin}/msgvault version")
    assert_match "package: homebrew", output
    assert_match(/commit:\s+\h{40}/, output) if build.stable?
    assert_match "brew upgrade msgvault", shell_output("#{bin}/msgvault update 2>&1", 1)

    port = free_port
    (testpath/"config.toml").write <<~TOML
      [server]
      api_port = #{port}
    TOML

    system bin/"msgvault", "init-db"
    assert_path_exists testpath/"msgvault.db"
    assert_match "<title>msgvault</title>", shell_output("curl --fail --silent http://127.0.0.1:#{port}/")

    # Build the analytics cache, which runs DuckDB's Parquet ETL over the (empty)
    # database and so exercises the dynamically linked libduckdb.
    system bin/"msgvault", "build-cache"

    assert_match(/Messages:\s+0/, shell_output("#{bin}/msgvault stats"))
  ensure
    system bin/"msgvault", "daemon", "stop"
  end
end
