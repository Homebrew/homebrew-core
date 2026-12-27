class LandoCli < Formula
  desc "Cli part of Lando"
  homepage "https://docs.lando.dev/cli"
  url "https://github.com/lando/core/archive/refs/tags/v3.27.0.tar.gz"
  sha256 "b255297043682d5e0906c3d4a1153784615c75de1fbb572657e0795949134b3d"
  license "MIT"
  head "https://github.com/lando/core.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f4be75fd97beef9ccf42883c0b98800cd15cc51531c954960f068987e2e146cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1fc3e483f7b8854ab31708f81228feb8462b62e224539e0369ef18726cc65eea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1fc3e483f7b8854ab31708f81228feb8462b62e224539e0369ef18726cc65eea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1fc3e483f7b8854ab31708f81228feb8462b62e224539e0369ef18726cc65eea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "071f9cd3cb1d3fce1e511a55210e951a02c5035cfc5ff35fa868ec1da734a5a8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6ef930b9613dfd87f47a0986bb94c3629f5b7f90609898f8540857b2f5c5f588"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install libexec.glob("bin/*")
    bin.env_script_all_files libexec/"bin", LANDO_CHANNEL: "none"
  end

  def caveats
    <<~EOS
      To complete the installation:
        lando setup
    EOS
  end

  test do
    assert_match "none", shell_output("#{bin}/lando config --path channel")
    assert_match "127.0.0.1", shell_output("#{bin}/lando config --path proxyIp")
  end
end
