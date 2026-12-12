class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.39.0.tar.gz"
  sha256 "11d4c54e416b87de4921bec4e7205cf6958506b4eec72d4b80f42562958efdf3"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "d1add6bcc8eb33e984f3020b38c45f811a829f9e1c3434778226a50b5f25d5b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "afe8f773f313033a972d51f3afada480e53a6bf01bfe1ca8078f2312689ba53b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99ab84f144bbc4cd4e8739cdc97b6cf2b276c1598641806f5eb2c2c8b26729ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1295bf158965c43c616f7172e13c4b3d30224de4af8345617dce4f97c6dc0ad"
    sha256 cellar: :any,                 arm64_linux:       "3dbf085e73599f9716c785f8be85a3abb2992c1e2ff27faba84d329148a3b9e3"
    sha256 cellar: :any,                 x86_64_linux:      "ab38523f418aec8e18270b356f73fce00175ac6a11c47d9b3063a62717f448ce"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  uses_from_macos "sqlite"

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["MEMEX_ORT_DYLIB_PATH"] = formula_opt_lib("onnxruntime")/shared_library("libonnxruntime")
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args(features: "ort-load-dynamic"), "--no-default-features"
  end

  service do
    run [opt_bin/"memex", "daemon", "run"]
    keep_alive true
    log_path var/"log/memex.log"
    error_log_path var/"log/memex.log"
  end

  test do
    source = testpath/"claude"
    source.mkpath
    (source/"brew-session.jsonl").write <<~JSONL
      {"type":"user","uuid":"brew-user","sessionId":"brew-session","timestamp":"2026-01-01T00:00:00Z","cwd":"#{testpath}","message":{"role":"user","content":"Find the homebrewneedle conversation."}}
      {"type":"assistant","uuid":"brew-assistant","sessionId":"brew-session","timestamp":"2026-01-01T00:00:01Z","cwd":"#{testpath}","message":{"role":"assistant","content":[{"type":"text","text":"The homebrewneedle conversation was found."}]}}
    JSONL
    root = testpath/"index"
    root.mkpath
    (root/"config.toml").write "auto_index_on_search = false\n"
    system bin/"memex", "index", "--only-source", "claude", "--claude-path", source,
                       "--no-embeddings", "--root", root
    output = shell_output("#{bin}/memex search homebrewneedle " \
                          "--root #{root} --machine local --mode lexical --full")
    results = output.lines.map { |line| JSON.parse(line) }
    assert_equal 2, results.length
    assert_equal ["brew-session"], results.map { |result| result.fetch("session_id") }.uniq
    results.each do |result|
      assert_match "homebrewneedle", result.fetch("text")
    end
  end
end
