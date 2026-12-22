class StressNg < Formula
  desc "Stress test a computer system in various selectable ways"
  homepage "https://github.com/ColinIanKing/stress-ng"
  url "https://github.com/ColinIanKing/stress-ng/archive/refs/tags/V0.22.03.tar.gz"
  sha256 "b08a98459fd4570f0638315dd88ae0b29e117d19e46651349d81997a25335fc4"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1797876f7d328c4819787596ddbd2572cd453002ac62d5f35f92a586c795b6f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e8a27b45fb2dc95876a0faaa57544081b5035f73c49f46be4f477dcdedb88a5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5faaece3f9000c06295c1122ca4fa289891fbcc4aea42f42a76725e9351eb6c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f80fd8aea900ddc6358ec7cf969d0aed9a65eccf116be01906c2d871f7f414c5"
    sha256 cellar: :any,                 arm64_linux:       "426c18647e3fc728def605c43a73d5d0c531994041e633554b5a163676364461"
    sha256 cellar: :any,                 x86_64_linux:      "68e3a304e1dce9af5718cc88996c4b6927ddc586732c825d674d97b22c84952b"
  end

  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "acl"
    depends_on "gmp"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # disable target_clones so no non-baseline (AVX-512) code lands in the bottle
    ENV.append_to_cflags "-DHAVE_BUILD_SMALL" if Hardware::CPU.intel?

    inreplace "Makefile" do |s|
      s.gsub! "/usr", prefix
      s.change_make_var! "BASHDIR", prefix/"etc/bash_completion.d"
    end
    system "make"
    system "make", "install"
    bash_completion.install "bash-completion/stress-ng"
  end

  test do
    output = shell_output("#{bin}/stress-ng -c 1 -t 1 2>&1")
    assert_match "successful run completed", output
  end
end
