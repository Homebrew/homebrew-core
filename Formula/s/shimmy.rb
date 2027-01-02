class Shimmy < Formula
  desc "Small local inference server with OpenAI-compatible GGUF endpoints"
  homepage "https://github.com/Michael-A-Kuykendall/shimmy"
  url "https://github.com/Michael-A-Kuykendall/shimmy/archive/refs/tags/v2.7.2.tar.gz"
  sha256 "53894ea608384a28cbd10e9c6a2f00b24ffd1effd5ce84fb8f71df05d39d38e4"
  license "Apache-2.0"
  head "https://github.com/Michael-A-Kuykendall/shimmy.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "de18bea0cff2985cff5467f40a771f29544978a0972a760baaf6bd5de02b2f76"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06355ca2f4dfdef14049723561a8166049b251f7ed70025941d3ffcf78800711"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04c04adcdff62c70c25b57efebb44f9dce90abcfbb91e61c18a88d9aefee5a5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7681a80c4ec112f9453c20ebd7bb181532d16d63c4cb4ce22950ab194b1f69ca"
    sha256 cellar: :any,                 arm64_linux:       "6f0e35df4746d6184883dafc83fe95725666b70b73db79724de1780e889ee422"
    sha256 cellar: :any,                 x86_64_linux:      "b8b242df57910393e9070a43cdcc457c8b8cabeb66a4f533994a48c5c38d792f"
  end

  depends_on "cmake" => :build # for llama-cpp-sys-2
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang

  resource "homebrew-test-gguf", :test do
    url "https://huggingface.co/ChristianAzinn/gte-small-gguf/resolve/main/gte-small.Q2_K.gguf?download=true"
    sha256 "71bc9beaecd0a3c5f075b8959f84c4cdf6c27dbc39930b0ab4d7c443b9373bc6"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  service do
    run [opt_bin/"shimmy", "serve", "--bind", "127.0.0.1:11435"]
    keep_alive true
    log_path var/"log/shimmy.log"
    error_log_path var/"log/shimmy.error.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shimmy --version")

    resource("test-gguf").stage testpath/"models"
    output = shell_output("#{bin}/shimmy list")
    assert_match "Total available models: 1", output
  end
end
