class Msgvault < Formula
  desc "Archive a lifetime of email and chat with offline search and analytics"
  homepage "https://github.com/kenn-io/msgvault"
  url "https://github.com/kenn-io/msgvault/archive/refs/tags/v0.29.0.tar.gz"
  sha256 "13bd6b7fcba99cd610ed919e86e37858a6b771128572332de13adabede1c48a9"
  license "MIT"
  head "https://github.com/kenn-io/msgvault.git", branch: "main"

  bottle do
    manifest_sha256 "43fe054a0b80f6bee17c105871c17e205c7dd4f4f0f3f9c44b4fef0f90e67c9f"
    sha256 cellar: :any, arm64_golden_gate: "42f13ba481b10341534aca0c3dd6a0e2f61961cbdb093643f92f3119a2f53fb8"
    sha256 cellar: :any, arm64_tahoe:       "ee8196adab9f81f66760ad7a7d7017e75edf03f4b9665fd2eed5f6a90b066879"
    sha256 cellar: :any, arm64_sequoia:     "4d5cad957e40cf759fa930f1fe2a7783f19539e30e22f9328f006cc6767e0087"
    sha256 cellar: :any, arm64_linux:       "488323a3b98b34149009a090a0ec7dafaa28ba276d5ade0fe3051cf9127b2fc5"
    sha256 cellar: :any, x86_64_linux:      "284e5b7393572be51f58715e29ec8c7e08b90554623411f5d295604501f58f8b"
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
