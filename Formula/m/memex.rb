class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.40.0.tar.gz"
  sha256 "106a388ac61c14e49a26d7467a003cfdfa2e3ef1c424972ff6da9b7854eae460"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "d528b0e3d64d2181e88090ccd7ecf5a17f872c14b9dc6d123215d232b22b24f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc9025b972269d4b9681b3049b7e47d650881186f08558ca89312b4e7feb3da8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ee9b053850fa1b1547cea4b16c81638532ec6903f092bce69a6913e00f1f66e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "979c24acf7e35e7b608ceaddf1176373766b8b75ef1a0ed1cc524a884ea7fcbe"
    sha256 cellar: :any,                 arm64_linux:       "67c056df66fc523f7b21abf9753417fa3c322a8f6ab0f1ee249192d07a7377a9"
    sha256 cellar: :any,                 x86_64_linux:      "e149d5ef5d8bd0c029507baf7fed6b112581ca30cf37b07b95f2858d3cba9cba"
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
