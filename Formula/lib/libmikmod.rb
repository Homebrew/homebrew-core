class Libmikmod < Formula
  desc "Portable sound library"
  homepage "https://mikmod.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/mikmod/libmikmod/3.3.18/libmikmod-3.3.18.tar.gz"
  sha256 "5d875a9e15a5579bf35fbbda163f7dc5ac445d50afd67e6bb726e2c72d15439a"
  license "LGPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/libmikmod[._-](\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "fc334b2eb92cff0af3062d41759e60d0eb1f415d0a4626f739c80ed445fda779"
    sha256 cellar: :any, arm64_golden_gate: "07011a72e9a0f67954cf8e8dc28ea29ff4597eede2a37eaee663b171378ab9d7"
    sha256 cellar: :any, arm64_tahoe:       "ff99dcf731659eaabf7c396e0fd196ee58798b0f09b9dd86fe83e7c419a2591c"
    sha256 cellar: :any, arm64_sequoia:     "a2ba966f8379bad1bee2420129e6ae0db15999ae7be9a39d5363fa7151ef295d"
    sha256 cellar: :any, arm64_linux:       "c24e84c85ab0cc9d49aeacb98c1c24f6a678269d1419ee45600533e72df39b71"
    sha256 cellar: :any, x86_64_linux:      "f18209a1fbcc3180a6d5322fb7e306fd9446cbc503741dd2891e76d958b63553"
  end

  deny_network_access!

  def install
    mkdir "macbuild" do
      # macOS has CoreAudio, but ALSA, SAM9407 and ULTRA are not supported
      system "../configure", "--prefix=#{prefix}", "--disable-alsa",
                             "--disable-sam9407", "--disable-ultra"
      system "make", "install"
    end
  end

  test do
    system bin/"libmikmod-config", "--version"
  end
end
