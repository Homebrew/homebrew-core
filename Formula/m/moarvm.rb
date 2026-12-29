class Moarvm < Formula
  desc "VM with adaptive optimization and JIT compilation, built for Rakudo"
  homepage "https://moarvm.org"
  url "https://github.com/MoarVM/MoarVM/archive/refs/tags/2026.12.tar.gz"
  sha256 "fd6c1c1993c30ec7efe89fce69987160c9ad1cf941ffc3422118e3615f11e8f2"
  license "Artistic-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "76d0e23b3e69b9e0cd60eabb036f5460434a094a6e9f720a7fce9f6c4b1692cb"
    sha256 arm64_golden_gate: "67b458811eafd8b591b4e453485db99ebda781210c68f9280e8d9ed050df749d"
    sha256 arm64_tahoe:       "7c745a7aa6c4e637ae74ed2f9a920ad83047f0049b4727801a8969605095689c"
    sha256 arm64_sequoia:     "8828a9bbea189206c61fc38c5afeca18489df9aaf76efaf1e53545eb227c66d8"
    sha256 arm64_linux:       "59692298507854d661a9d0f73a6ff61bf54f781358c14e86bececf6fc647a0c0"
    sha256 x86_64_linux:      "09e48ca379307ee147ac5ee33c07a53751c9df03ed5a5fc403b7a88b1f99be9c"
  end

  depends_on "pkgconf" => :build
  depends_on "libtommath"
  depends_on "libuv"
  depends_on "mimalloc"
  depends_on "zstd"

  uses_from_macos "perl" => :build
  uses_from_macos "libffi"

  conflicts_with "moor", because: "both install `moar` binaries"
  conflicts_with "rakudo-star", because: "rakudo-star currently ships with moarvm included"

  resource "cmp" do
    url "https://github.com/MoarVM/cmp/archive/refs/tags/v18.tar.gz"
    sha256 "42a70bff620eaec2c05a6205bc6b550ed82354f078d36a36c27a0f79e6d0b67f"

    livecheck do
      url :url
    end
  end

  resource "dynasm" do
    url "https://github.com/MoarVM/dynasm/archive/847ea5d910c706cc7b69bffe0a5f0567fd2b15bd.tar.gz"
    version "847ea5d910c706cc7b69bffe0a5f0567fd2b15bd"
    sha256 "f2c0c54cf3a8a829d8d238265b5e0857a4e42a6ef545b7be1c5dbd96df72fda3"

    livecheck do
      url "https://api.github.com/repos/MoarVM/MoarVM/contents/3rdparty/dynasm?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  resource "ffc.h" do
    url "https://github.com/kolemannix/ffc.h/releases/download/v26.09.01/ffc.h"
    sha256 "dc061f49e9e6cfef03b425ecc1d48991c526eeb41e0654ec8804766aad78da68"

    livecheck do
      url :url
    end
  end

  resource "rapidhash" do
    url "https://github.com/Nicoshev/rapidhash/archive/refs/tags/rapidhash_v3.tar.gz"
    sha256 "2e708bb2be76fd76f1e5d75bb3145d058e2dad0c5b0022646f84ec83aeff400d"

    livecheck do
      url :url
    end
  end

  resource "zmij" do
    url "https://github.com/vitaut/zmij/archive/refs/tags/v1.2.tar.gz"
    sha256 "13e11c9309fab358d5b6f656050e4f3efa1d20ecf15958ae9055382d07b0268f"

    livecheck do
      formula "zmij"
    end
  end

  resource "nqp", :test do
    url "https://github.com/Raku/nqp/archive/refs/tags/2026.12.tar.gz"
    sha256 "8cdcc0260bce9f9dd54a6f9c63860404cb07796206f60baed9a383da156fce76"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def install
    resources.each do |r|
      next if r.test?

      (buildpath/"3rdparty"/r.name).install r
    end

    configure_args = %W[
      --c11-atomics
      --has-libffi
      --has-libtommath
      --has-mimalloc
      --has-libuv
      --optimize
      --pkgconfig=#{formula_opt_bin("pkgconf")}/pkgconf
      --prefix=#{prefix}
    ]

    system "perl", "Configure.pl", *configure_args
    system "make", "realclean"
    system "make"
    system "make", "install"
  end

  test do
    testpath.install resource("nqp")
    out = Dir.chdir("src/vm/moar/stage0") do
      shell_output("#{bin}/moar nqp.moarvm -e 'for (0,1,2,3,4,5,6,7,8,9) { print($_) }'")
    end
    assert_equal "0123456789", out
  end
end
