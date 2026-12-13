class Cln < Formula
  desc "Class Library for Numbers"
  homepage "https://www.ginac.de/CLN/"
  url "https://www.ginac.de/CLN/cln-1.3.8.tar.bz2"
  sha256 "b57abf0193e637b651bc2372a304fd12414ebb6357afde6c3c4b38812e88e08f"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?cln[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "d76398d3ffe18470bcc5358aa0a4437a989552bb5183f828b1ae062e378e9d82"
    sha256 cellar: :any, arm64_golden_gate: "4a67fb0d90e133294b177e29d69d88e9a4971112368d20d4a497cdf8ca5d35ba"
    sha256 cellar: :any, arm64_tahoe:       "db4e6105c5db38138861c3e34767091f609e70c1e4dfbd1fe03d5e769982a9e4"
    sha256 cellar: :any, arm64_sequoia:     "adc120cb87b24b8e61988b8da4cf8a2338a60590241401866a6e1a4304b7bdf6"
    sha256 cellar: :any, arm64_linux:       "fc1807e047034051629db6fe045f6966925eb50322400ec238a8497e4dbc1596"
    sha256 cellar: :any, x86_64_linux:      "341557817adedbe227d22e4821630d7db980fff4c38f7256733074a150126a47"
  end

  head do
    url "git://www.ginac.de/cln.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "wget" => :build

    on_system :linux, macos: :ventura_or_newer do
      depends_on "texinfo" => :build
    end
  end

  depends_on "gmp"

  deny_network_access!

  def install
    # Apple clang 21 miscompiles the negative-index-via-unsigned idiom in `cl_DS.h`, breaking `make check`
    ENV.append_to_cflags "-fwrapv-pointer" if DevelopmentTools.clang_build_version >= 2100

    system "./autogen.sh" if build.head?
    system "./configure", *std_configure_args
    system "make"
    system "make", "check"
    system "make", "install"
  end

  test do
    assert_match "3.14159", shell_output("#{bin}/pi 6")
  end
end
