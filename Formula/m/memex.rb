class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.39.0.tar.gz"
  sha256 "11d4c54e416b87de4921bec4e7205cf6958506b4eec72d4b80f42562958efdf3"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "ac7fc91f7c8863611d1f3fa41eaf7450dae908ebd646cdf659544d5245f45818"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "39ce6ad17033ccb7e882a3378ad72423ad37f2396b4be3c0362d25adcc7c6e28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "49b6d33d922897fa30948c8dd3fd6c4b4d00d11b0dea1f179eb24f50f52ccf0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6cfa4135b159b71e329d58c5188abba09a4c2c166aa3c3a560a317ae57b03f5"
    sha256 cellar: :any,                 arm64_linux:       "49c7442271e984dfc601a98bde8701e6611a8203b24b2f27ed859d87be987896"
    sha256 cellar: :any,                 x86_64_linux:      "94a2c7cb3ad74aabc4e96fe3c31ba6888b6bfe04a5ed02186087d7899c17fb9b"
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
