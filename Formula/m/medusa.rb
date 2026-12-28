class Medusa < Formula
  desc "Solidity smart contract fuzzer powered by go-ethereum"
  homepage "https://secure-contracts.com/program-analysis/medusa/docs/src/"
  url "https://github.com/crytic/medusa/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "bd3d9245b66c49829442a34ea439c90b4f88523bcbc3de96da24c27048895147"
  license "AGPL-3.0-only"
  head "https://github.com/crytic/medusa.git", branch: "master"

  bottle do
    manifest_sha256 "848690d1fe7e4c52607aab99170e3714904d8496489ad641485b3f6961723c28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3af9c5d9f2094b9ee5fad0d11e0027c131d2259e40821ea3409b8b0bfefff9c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e2e1f4ca1bc5b20c610b7be874795779b32b9fd1e351a954c5ce801525dd0b2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "90d214202fa7865d805f3d89224f40ebe88c85b688e809a690c9ae91d9e5672b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9965db743a67cd0cf00c9320bb8075228125d95e707360e9db00282ac2738b58"
    sha256 cellar: :any,                 x86_64_linux:      "1c0f86fd917030a76ad2c8c8344bcc1ee21e068a65a58393f92946e69fcbc304"
  end

  depends_on "go" => :build
  depends_on "solidity" => :test
  depends_on "crytic-compile"

  conflicts_with "bash-completion", because: "both install `medusa` bash completion"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"medusa", "completion", shells: [:bash, :zsh])
  end

  test do
    (testpath/"test.sol").write <<~SOLIDITY
      pragma solidity >=0.8.0;
      contract Test {
        function assert_true() public {
          assert(true);
        }
        function assert_false() public {
          assert(false);
        }
      }
    SOLIDITY

    fuzz_output = shell_output("#{bin}/medusa fuzz --compilation-target #{testpath} --test-limit 100", 7)
    assert_match(/PASSED.*assert_true/, fuzz_output)
    assert_match(/FAILED.*assert_false/, fuzz_output)
  end
end
