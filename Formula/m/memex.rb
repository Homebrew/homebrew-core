class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.43.5.tar.gz"
  sha256 "4efe21f49b919126a72914313106e9c2c44352337ff6e77ce4e0b84adb1dabc6"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "0e9f63a2ed8652b796474f64bc8e8e784f50280b96729b963be77345e07bbd2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "761e6886b091b5f1758135321e629f144df950ff5f3e98d8d55bd4d15748b8fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19307cac75566e218b9c4d241a28775878ef2ed44b7361318771249801873958"
    sha256 cellar: :any,                 arm64_sequoia:     "35fa4a5fbd59447ab7b1cf636145d2756445480789770069c59ae0b383b6892a"
    sha256 cellar: :any,                 arm64_linux:       "b7c5dd0993070e569a2cb61a9cd8bfe29c61820f785c27a4bec66e30d5b725ab"
    sha256 cellar: :any,                 x86_64_linux:      "2cc29fea0e2f042b5dac5a9176a1bc811652c6fe0d4af58570c0a4b6844a3540"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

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
