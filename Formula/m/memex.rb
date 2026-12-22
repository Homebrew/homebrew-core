class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.41.1.tar.gz"
  sha256 "7068df1a8f83a563ce6471a14cacfd7addc2f6097bb8f80d4d58ba61f86ec402"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "47c1bd1ee60a62e4f5e66e7a122a3ce7aee07b4533784778753eef6e57e3858d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "783e04e3760440c5b34e27225dd953abfd675622624b162c0bcce26b9a3d66b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d54bf508e3d73aab26d6b82c0dd80c87acfe98917ea4b19ea2ccceb6d7cd1e3f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86c09ea4d6df5a5734ddabca9589f9ffcac87622c6f3d005dcad440e4d6e901c"
    sha256 cellar: :any,                 arm64_linux:       "d20490b32f9509d5feb078bb2926e8a1b85f3de3664f544e02ab7a5ad81ce800"
    sha256 cellar: :any,                 x86_64_linux:      "17060a97ad5ec70b40b2ba8b50639d4c6b9869789180bcfb070a8b1a33320a2e"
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
