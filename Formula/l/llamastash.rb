class Llamastash < Formula
  desc "Terminal-native local LLM orchestrator and proxy"
  homepage "https://github.com/llamastash/llamastash"
  url "https://github.com/llamastash/llamastash/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "364d2cb5153253e5b9546ec4f701a579b2efda27a965add545c7275e0920b63e"
  license "MIT"
  head "https://github.com/llamastash/llamastash.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(:?\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4ed051eed97d6688a0abc9fb1d8ed6138fa0246fe685040be33623426b0b47a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b94948110fc1264f1a8a88abab7341486b41b796467d9a19294f8d7373be373b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c1e85e7109c7c9eeb2bfdd3151182af97bcfd66fba9c505928f21f41e70d60b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "888db9f0e664015c61a89f7b12ffe87f0ef87778193404fccb793656b7101bcc"
    sha256 cellar: :any,                 arm64_linux:       "bac7da538d714f63f6fece25ee482d46096bf53ddb5f2570dc3be4e624669ffc"
    sha256 cellar: :any,                 x86_64_linux:      "b91d9703465189c5e743e26b68b66d1d5dfe16245dee68897db0f4d7aabba726"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "llama.cpp"

  on_linux do
    depends_on "wayland"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"llamastash", "completions")
  end

  service do
    run [opt_bin/"llamastash", "--llama-server", formula_opt_bin("llama.cpp")/"llama-server",
         "daemon", "start", "--foreground"]
    keep_alive true
    log_path var/"log/llamastash.log"
    error_log_path var/"log/llamastash.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/llamastash --version")

    output = JSON.parse(shell_output("#{bin}/llamastash knobs --backend llamacpp --json"))
    assert_equal "llamacpp", output.fetch("backends").first.fetch("backend")
    split_mode = output.fetch("backends").first.fetch("knobs").find { |knob| knob["id"] == "split-mode" }
    assert_equal %w[none layer row tensor], split_mode.fetch("choices")
  end
end
