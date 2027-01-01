class Shimmy < Formula
  desc "Small local inference server with OpenAI-compatible GGUF endpoints"
  homepage "https://github.com/Michael-A-Kuykendall/shimmy"
  url "https://github.com/Michael-A-Kuykendall/shimmy/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "f353b785c16562c22f7b12149abead640feed48493cb173d5ab2d4f9e46b2704"
  license "Apache-2.0"
  head "https://github.com/Michael-A-Kuykendall/shimmy.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c8cea0c368687ca2c46061115b409fd58db9c36ce8c6b1ff16453ff51bb58c99"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c41aaa27da92e6a450b73f11ad4c6a7165e72c735f4a4bafb0029e77fea72139"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acc2059e7912f8eab88dd93adc9d6ae741a88ef0faf25b0a626dd7c7e8bfe24c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cee129095ae1e048245c1bcfd4b0563ff8cc9a2e380c218dc4819cff9811c0e5"
    sha256 cellar: :any,                 arm64_linux:       "db1d3a89b2a2a01cdf078027bb02d0e40bd87476d7cd7a8c8859a0e4b26b5fd2"
    sha256 cellar: :any,                 x86_64_linux:      "934d2c1086268640aee4ad677ea41e5e68f8c65ffe50cba4ed032f4cb8693eb1"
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
