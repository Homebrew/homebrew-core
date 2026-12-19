class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.41.0.tar.gz"
  sha256 "591ce65c029df205fc41c153d694b02fa0e9e16add3538e17105981e05609b21"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "5f56fa78691929fb8a97aabcbc654a93211b0e56f86cdb8fba281cdbc5bd7d44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3555c6e5bede61fd9936f6088d2c1dd8e0662d817c19c12afe1ef3b2485212b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa13c90e5e1fdfddcc45279e89282f0d79a7d013237482884214b09209d0f9ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "095eb554ddd6af488aa886b943d2ef404c91b8f03e34ba817e0eae5af026224f"
    sha256 cellar: :any,                 arm64_linux:       "11bfd508fdfd49f8109da4c946b914cd8f547c512d48b3c7dc853a7237255c2d"
    sha256 cellar: :any,                 x86_64_linux:      "583887222c907c41e0fea181079edd9ccd3363560925d35b3947ead72d03b1a2"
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
