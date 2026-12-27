class Memex < Formula
  desc "Index and search local agent conversation history"
  homepage "https://github.com/nicosuave/memex"
  url "https://github.com/nicosuave/memex/archive/refs/tags/v0.43.5.tar.gz"
  sha256 "4efe21f49b919126a72914313106e9c2c44352337ff6e77ce4e0b84adb1dabc6"
  license "MIT"
  head "https://github.com/nicosuave/memex.git", branch: "main"

  bottle do
    manifest_sha256 "1495c4690cba272a68afa176e3eb23635a6de0bec97feae3bb6079f140b5f786"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "16760d5429994e0face4e21871d8152fb4251524c524d7e7c1bb4ebb159d1bd3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1854814a97b7ef737d704bd571bf87c24e35d4a561bb57531fea0cf3ab5c93d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cad86f3c112cb77d605f4df8ac70d76c32d5fccf6ee5328820ebc132947ac7b"
    sha256 cellar: :any,                 arm64_linux:       "e1fb016bed5b73d9fcdc433e3d1e341ab2abc939acd22c1cdc167b260eafef3d"
    sha256 cellar: :any,                 x86_64_linux:      "fc1117b86b351daa0a4e20b4392b6390ac61ccc8b5fc9e58e297a94be2fee250"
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
