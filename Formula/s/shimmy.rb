class Shimmy < Formula
  desc "Small local inference server with OpenAI-compatible GGUF endpoints"
  homepage "https://github.com/Michael-A-Kuykendall/shimmy"
  url "https://github.com/Michael-A-Kuykendall/shimmy/archive/refs/tags/v2.7.1.tar.gz"
  sha256 "344de523798b7a904e937cb36e70bfb180eeb4c495f66bffa54523b29f33bae2"
  license "Apache-2.0"
  head "https://github.com/Michael-A-Kuykendall/shimmy.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2fcd4169890fa0a3de615624cc937f18df67e38705f54a95a04b73d940b4082d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "51273bcd9a00c8401944454a61c7b827e0ce3fc6256eaea8d74a509753941d9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3dd6dcfc3207ec1dbe4ed6f3e44dda977baf2ec140b1ca1b04b283a9c8dc44bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c44536f870a14ef9e0d66b42820c25e90204e926991640b50e04e221e185c11e"
    sha256 cellar: :any,                 arm64_linux:       "211c03c94acbe0087d31f0d463c78669499406a9a57aa1609fa3ebd404c0b2f5"
    sha256 cellar: :any,                 x86_64_linux:      "c8c75421e751ec3995e97142a94eee5db5b74cea4018a149274f0ccd0d1e583b"
  end

  depends_on "cmake" => :build # for llama-cpp-sys-2
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang

  resource "test-gguf", :test do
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
