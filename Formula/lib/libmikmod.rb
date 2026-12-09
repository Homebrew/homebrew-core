class Libmikmod < Formula
  desc "Portable sound library"
  homepage "https://mikmod.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/mikmod/libmikmod/3.3.17/libmikmod-3.3.17.tar.gz"
  sha256 "5bc13934eea726d6a8d6494ddce76b5a56a0388c1439bc48b857e384b164726b"
  license "LGPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/libmikmod[._-](\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "ab3a79a0a7c47aaabc868d52f647bd4d9fc2e02cd6843ccd4f9f4ec7eacc40a6"
    sha256 cellar: :any, arm64_golden_gate: "cc30503086a98d3844a1edf32328f0df7fde26a4ac47acf36790881d4f789c75"
    sha256 cellar: :any, arm64_tahoe:       "e768511022dd20ce7448ddcf6e230edb645fd1cb97dc872a6d54121ceea5f40f"
    sha256 cellar: :any, arm64_sequoia:     "a5d302cf223972edd5c3824fee228904a98a9145875d788c7ab6cbcccca9364d"
    sha256 cellar: :any, arm64_linux:       "1180314fb42d25c136e449d7ddab9f098a33023997a3e6fec6e6d6a6662eae9f"
    sha256 cellar: :any, x86_64_linux:      "f44ce4438d96def94e1062907d9383e1f899f4359b0a2489a0fc3a74a04bac8e"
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
