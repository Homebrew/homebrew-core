class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.37.0.tar.gz"
  sha256 "18dfc58c943012641aa8de5cbbaecf603f11f7cf793b11e180f8ca099b6a20dd"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "c9de4c48ee4d8869dda494114cb5de5b8b9ef03c18768ae11f55d2d6b7cfc254"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd9c1b0d3e864b819a5b5425cd0675405042970be0f5009cfc1081b75f29e039"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5917d148c99f2e24ad363984ba5e05fb419e37d2ed938980a0229d9943d79fae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6045c54c42101216aca3a11fb62c09fb48d8b32ae3b7599681525dde7eff28e"
    sha256 cellar: :any,                 arm64_linux:       "43854b52420489a9cddcee7c19bb2f1ed58f81cc2985699b9672d7d32941b1e4"
    sha256 cellar: :any,                 x86_64_linux:      "2a9a4bd614466992bda2ba59d4598a3ea3fd6404123439cc60b29c26eca6ba7c"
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
