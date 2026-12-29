class Ghostunnel < Formula
  desc "Simple SSL/TLS proxy with mutual authentication"
  homepage "https://ghostunnel.dev/"
  url "https://github.com/ghostunnel/ghostunnel/archive/refs/tags/v1.12.1.tar.gz"
  sha256 "a1631efe837b47192c6a2c82a2bbecefc75d16ea44da942310b68270351432c7"
  license "Apache-2.0"
  head "https://github.com/ghostunnel/ghostunnel.git", branch: "master"

  bottle do
    manifest_sha256 "91316c1c536cfd2c06a6bcfe95b7303f5ec84115dde0a530e279a57bd6447a02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba8dd5abcbae276c2fc427aaeeff55a1a226bda79ae7ca61f7478039ffa228ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55d7c0e0df79541105a52be583cd08137b5141d1b6283a103278d031f33c1ff0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a82b925a01a8cb576a6d00a9a1f7178591fc3e3687cdbfa5f1d39f4a73d919e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "be86567fda46112768bee15c4fe6bb2178b5936303d118028ffc6b05af43950b"
    sha256 cellar: :any,                 x86_64_linux:      "754f4c746bae60a7e49ccdfc6fc971a0bd009c4e27bbbfa4a87e736aee73625d"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"ghostunnel", shell_parameter_format: "--completion-script-",
                                                           shells:                 [:bash, :zsh])
  end

  test do
    port = free_port
    args = %W[
      --listen=localhost:#{port}
      --target=localhost:4
      --disable-authentication
      --shutdown-timeout=1s
      --connect-timeout=1s
    ]
    with_test_process(bin/"ghostunnel", "client", *args) do
      sleep 1
      shell_output("curl -o /dev/null http://localhost:#{port}/", 56)
    end
  end
end
