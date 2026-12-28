class Msgvault < Formula
  desc "Archive a lifetime of email and chat with offline search and analytics"
  homepage "https://github.com/kenn-io/msgvault"
  url "https://github.com/kenn-io/msgvault/archive/refs/tags/v0.29.0.tar.gz"
  sha256 "13bd6b7fcba99cd610ed919e86e37858a6b771128572332de13adabede1c48a9"
  license "MIT"
  head "https://github.com/kenn-io/msgvault.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "a8ff856f00c0d98106b073487d98decec3034a6e7036a07711483f5ff4bd0370"
    sha256 cellar: :any, arm64_golden_gate: "e86d6b21743ee90a0851dac14c5651ffafa2ba92e3b4a9550d8a103645a4600c"
    sha256 cellar: :any, arm64_tahoe:       "08f0a84dfa42ae869336e1b55ddf1b540fbe67ee1d9e0f0fd22ca6ce8c5c4f6a"
    sha256 cellar: :any, arm64_sequoia:     "2bd633ceb1c965d5f2f2be079a56ffb96d6ff9ca339bbe020bce2da845d40637"
    sha256 cellar: :any, arm64_linux:       "508eaa7e00bcf06edcadd13cd4a0d71be7329ef51a3610b49dd4697748dfa63a"
    sha256 cellar: :any, x86_64_linux:      "06e3d90784d3363f3bb6e7a49cdec282a56b2abcf7bfd0789e1f78603eadf107"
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
