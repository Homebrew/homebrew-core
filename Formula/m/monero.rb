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
    manifest_sha256 "deed907be5d44be6b7cfbe61eb409855b9c0dbe6cd31f209f499eaba8114d530"
    sha256 cellar: :any, arm64_golden_gate: "2cadb3eaf5a0e9bf14900a66806db6fdd60a8b737445ec28169e9d8503540d61"
    sha256 cellar: :any, arm64_tahoe:       "c327e0f65bdf25951bc63cefa57147cd5e479e5b05f693d9578b6f90a335c8ed"
    sha256 cellar: :any, arm64_sequoia:     "4ba42a24571b2ec7d449551addd4f8c3bce28dc6b13d19ae560b6066b1528157"
    sha256 cellar: :any, arm64_linux:       "a35ee7d54cbbb4e971f5235e7c700bbf5810bad40a4027f7c64690a85bc7afcd"
    sha256 cellar: :any, x86_64_linux:      "5795c68ad24490dd8f990136598e468a373f571a25f5944c22f36303208dfc2c"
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
