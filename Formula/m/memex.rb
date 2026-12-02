class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.36.0.tar.gz"
  sha256 "32b4e15fab4a8639163b2fa5cc5cdff576780d21ab632c807d2a65ff17245159"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "3e8ada1fa12b991316f98d34c2fabcf24d7c84b1d28bcef804352c76cf9c4cc2"
    sha256 cellar: :any, arm64_golden_gate: "f5e4ce65716846f18b6ad2eac6c1489f007af7eb10ca61fb935c9f69679dcf42"
    sha256 cellar: :any, arm64_tahoe:       "18f7246b251e1fb0784b41d030847c4b2aad8218da0922917805fc7e0f060631"
    sha256 cellar: :any, arm64_sequoia:     "aa7bcf19b79ed2e6dc356db49b051693d51fe0b067e5fa19b73d3a1162f71fad"
    sha256 cellar: :any, arm64_linux:       "c46bfefdd48b916dcf5b5d425a6053d888556a5a0c2d0967c180909ba3ff6c55"
    sha256 cellar: :any, x86_64_linux:      "e481838e6f543599174099ca9c29afbaca5c640f9fa98aea3a4ca7fe10fd27cc"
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
