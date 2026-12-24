class Msgvault < Formula
  desc "Archive a lifetime of email and chat with offline search and analytics"
  homepage "https://github.com/kenn-io/msgvault"
  url "https://github.com/kenn-io/msgvault/archive/refs/tags/v0.28.0.tar.gz"
  sha256 "b23779a4df0f56fd1a311a84280649618dcfb0e81037ddf4920985d362b3f7b7"
  license "MIT"
  head "https://github.com/kenn-io/msgvault.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "2aaa618dc0d1403c5f08c1fb9e3e7717e892513b3c2347bd01bc007ea11f3e21"
    sha256 cellar: :any, arm64_golden_gate: "f202a77b1a9bb6719fb8f7df58f5d7cff8e3ccc9c93f7cd6a4cb0f2abf422948"
    sha256 cellar: :any, arm64_tahoe:       "fcbd3a82de1c762f1be3fca36e09a68b601f9cab9330e4c6b9f416a84d8543ac"
    sha256 cellar: :any, arm64_sequoia:     "d0db06b4d9ae373f3b92992ee239583281eca49137c72d75805d9a2347beeaa8"
    sha256 cellar: :any, arm64_linux:       "aed94beb1ee5a776d20d68d36ffbf9cc4988e773fa66657d4340a3b67888b8ee"
    sha256 cellar: :any, x86_64_linux:      "83e76e2e902f78dea1fe91da4c74e881e8797e07a0c060ec9225339dceef8281"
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
