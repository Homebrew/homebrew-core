class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "b448eb8a41a658b0e0eea1c6297067ae3940f4851f48c68c01b834559d97767e"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "0befe6c84089475f7360767cf1b24eafc587525efe3639eb8e6691ce5f8211a4"
    sha256 cellar: :any, arm64_golden_gate: "4c96fee9a05c81ec463279a4fc5315cd4ec3bb4c3c62dcbb778c0ec3c0730aa0"
    sha256 cellar: :any, arm64_tahoe:       "172e975dd271c8269849396bcaa484d0765a45a958feec33155ad36d57e3d629"
    sha256 cellar: :any, arm64_sequoia:     "9fc43191518481b4a8bd179c0003c2d1d92ba769e6c9c62f3200039a1a563aa9"
    sha256 cellar: :any, arm64_linux:       "5e03ee614550569cbf47e82789b3e4ac9f316f1a6e507c8c61cc0204115f165b"
    sha256 cellar: :any, x86_64_linux:      "5035f3743607cd0776e2238648a3c5e07081e5d6d4df7348d0537b08915d5cd6"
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
