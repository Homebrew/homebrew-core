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
    manifest_sha256 "1a53f881bacc4840d58bc0e3295c0ba03730bef8613486a00bd04c0e8c8dfd0e"
    sha256 arm64_golden_gate: "1dbb1cfc3bf9802ab504e31a9e80eee5a6d0909a6374ef824d3795a81186153f"
    sha256 arm64_tahoe:       "d1c51c9bf2df2943d75b98d882b8dafc8926f4f8d80675f3134f3f52aab2838f"
    sha256 arm64_sequoia:     "84c8e844ad28ea9a4f55fdeb34807fd2fd6c7db99a614f09ec83cbc998ef886b"
    sha256 arm64_linux:       "04e817c15e48ea35aff8306eadab2bc48412627380d45f4a087ed50d7ab5f9b2"
    sha256 x86_64_linux:      "463ab8ae51abec7726b8bd289a79fa2bace559f931e83d7bf6bd038e4adc25e0"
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
