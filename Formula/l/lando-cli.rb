class LandoCli < Formula
  desc "Cli part of Lando"
  homepage "https://docs.lando.dev/cli"
  url "https://github.com/lando/core/archive/refs/tags/v3.26.9.tar.gz"
  sha256 "0e552b37ed2a38e6cc1467ed170bad9781b2eba4302545661dc00e6981a2456c"
  license "MIT"
  head "https://github.com/lando/core.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9300475c46225a2662f7cb5f87509f2dd7ce5445f61faba8ada7243bbb7893b8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ef94e0a91d24dec7cd9ec3238ffbfc004dbdc7eb1c98c8221f1151003e53370"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "48514fa0c92ef770de24b85dc19dd2364f1a54fa8a3f4ae4675998ecc1ec934a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "48514fa0c92ef770de24b85dc19dd2364f1a54fa8a3f4ae4675998ecc1ec934a"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "48514fa0c92ef770de24b85dc19dd2364f1a54fa8a3f4ae4675998ecc1ec934a"
    sha256 cellar: :any_skip_relocation, sonoma:            "48514fa0c92ef770de24b85dc19dd2364f1a54fa8a3f4ae4675998ecc1ec934a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f63020fe76bb1e48d488562506c947b90e3251b4100c6fcc1cda59754a3c7d4c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f63020fe76bb1e48d488562506c947b90e3251b4100c6fcc1cda59754a3c7d4c"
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
