class Monero < Formula
  desc "Official Monero wallet and CPU miner"
  homepage "https://www.getmonero.org/downloads/#cli"
  url "https://downloads.getmonero.org/cli/monero-source-v0.18.5.5.tar.bz2"
  sha256 "8f50ff05ec98187168c21d938beedf284a75e5bf12edd33b12e71e4eb4195fc4"
  license "BSD-3-Clause"
  revision 1

  livecheck do
    url "https://downloads.getmonero.org/cli/source"
    strategy :header_match
  end

  bottle do
    manifest_sha256 "cf8a6ab3e2b30aec40994bf846cccaae7d344941f6a6a466459e9fb0da72be7a"
    sha256 cellar: :any, arm64_golden_gate: "b878f8422fdaac544241ccbfe779ea69f8e696ab6fb13363ba2585cc3d30b420"
    sha256 cellar: :any, arm64_tahoe:       "ecdd42e0d48693995cc051205e07886de6766cf8a3292c4273ca887b603daad3"
    sha256 cellar: :any, arm64_sequoia:     "306163eda0e03df316464b17fcde6629f044cc429f46f020caa146e5c92e21f9"
    sha256 cellar: :any, arm64_linux:       "bc70dff2d597abfe8c83c42ebfc805eefe48160a3ba9a41489e7d95cd3445d26"
    sha256 cellar: :any, x86_64_linux:      "87cb54405327db62a2a80d30becafb38f672630e428fb1514e89f6022483b09f"
  end

  head do
    url "https://github.com/monero-project/monero.git", branch: "master"

    depends_on "libusb" # TODO: use on stable in 0.19 (?)
    depends_on "protobuf" # TODO: use on stable in 0.19 (?)
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "hidapi"
  depends_on "libsodium"
  depends_on "openssl@4"
  depends_on "readline"
  depends_on "unbound"
  depends_on "zeromq"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  service do
    run [opt_bin/"monerod", "--non-interactive"]
  end

  test do
    cmd = "yes '' | #{bin}/monero-wallet-cli --restore-deterministic-wallet " \
          "--password brew-test --restore-height 1 --generate-new-wallet wallet " \
          "--electrum-seed 'baptism cousin whole exquisite bobsled fuselage left " \
          "scoop emerge puzzled diet reinvest basin feast nautical upon mullet " \
          "ponies sixteen refer enhanced maul aztec bemused basin'" \
          "--command address"
    address = "4BDtRc8Ym9wGzx8vpkQQvpejxBNVpjEmVBebBPCT4XqvMxW3YaCALFraiQibejyMAxUXB5zqn4pVgHVm3JzhP2WzVAJDpHf"
    assert_equal address, shell_output(cmd).lines.last.split[1]
  end
end
