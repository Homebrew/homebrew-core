class DfuUtil < Formula
  desc "USB programmer"
  homepage "https://dfu-util.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/dfu-util/dfu-util-0.11.tar.gz"
  sha256 "b4b53ba21a82ef7e3d4c47df2952adf5fa494f499b6b0b57c58c5d04ae8ff19e"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "2eea3c79d0e8496e0397dff7d6cf22f89d401df063bdca627105a835c6e9c2f7"
    sha256 cellar: :any, arm64_golden_gate: "b44a6419430903e898d2d22b1ba3b57430ff43e8a54e977655373b4f8ac69f04"
    sha256 cellar: :any, arm64_tahoe:       "0091d1bec831cf57388a68a2e46c299bde957170c7c39c23d55c4fd76ff0460d"
    sha256 cellar: :any, arm64_sequoia:     "183ddb2f0ab62bd1418bae12b0fe5ed5bbc7fdf047851cdd89b362fa7ec4239d"
    sha256 cellar: :any, arm64_linux:       "138308bad4c6074006c3683c05166212a190bac63cf4fcb7f41bdc86d4e19692"
    sha256 cellar: :any, x86_64_linux:      "d848d5bdb812b880262a85dd653c696bf051a6cd537e3b518ef8d414574e9171"
  end

  head do
    url "https://git.code.sf.net/p/dfu-util/dfu-util.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libusb"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", *std_configure_args
    system "make", "install"
    (lib/"udev/rules.d").install "doc/60-dfuse.rules" if OS.linux?
  end

  test do
    system bin/"dfu-util", "-V"
    system bin/"dfu-prefix", "-V"
    system bin/"dfu-suffix", "-V"
  end
end
