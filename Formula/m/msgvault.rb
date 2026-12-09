class Msgvault < Formula
  desc "Archive a lifetime of email and chat with offline search and analytics"
  homepage "https://github.com/kenn-io/msgvault"
  url "https://github.com/kenn-io/msgvault/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "674f00a6e9f45eb467c0c8bcc3fcc6c2f154b7f46a98212766e8069e36d055c1"
  license "MIT"
  head "https://github.com/kenn-io/msgvault.git", branch: "main"

  bottle do
    manifest_sha256 "3dde5d315737bc34abc0d91e90d05ffddb17ddf5160a3c4c1b3c8188bef2e8e4"
    sha256 cellar: :any, arm64_golden_gate: "09c6776c71ad557143f7c5509204cae6f86a6b484f00e5e44c2660b3bc44e3f3"
    sha256 cellar: :any, arm64_tahoe:       "bffba2f1cf81255569c33b806865cf49bab6f89e2c3620349dc482f1bb0324be"
    sha256 cellar: :any, arm64_sequoia:     "6ca501ea126c23514c6c92389937bcfe5e798e23ca500650ed4d6e25dcb512f2"
    sha256 cellar: :any, arm64_linux:       "76d2ea8766897ed0d9ea5732240343e05abc415f1ca01ea1e08b0f6cfb83ab18"
    sha256 cellar: :any, x86_64_linux:      "973fd698ea2e82399ee9c5f4e48381470c690b8e9254e305d2c019a704aab0d9"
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

    ldflags = "-X go.kenn.io/msgvault/cmd/msgvault/cmd.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, tags: "fts5 sqlite_vec duckdb_use_lib"), "./cmd/msgvault"
  end

  test do
    ENV["MSGVAULT_HOME"] = testpath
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
