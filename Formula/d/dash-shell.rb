class DashShell < Formula
  desc "POSIX-compliant descendant of NetBSD's ash (the Almquist SHell)"
  homepage "http://gondor.apana.org.au/~herbert/dash/"
  url "https://cdn.netbsd.org/pub/pkgsrc/distfiles/dash-0.5.13.6.tar.gz"
  mirror "http://gondor.apana.org.au/~herbert/dash/files/dash-0.5.13.6.tar.gz"
  sha256 "26aac476f476cef391c600cb064417d82a5465d8fc7c4fd56158c276e86538c1"
  license "BSD-3-Clause"
  head "https://git.kernel.org/pub/scm/utils/dash/dash.git", branch: "master"

  livecheck do
    url "http://gondor.apana.org.au/~herbert/dash/files/"
    regex(/href=.*?dash[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5b5aedffcecb27eb14c903db477adee94a718ccf1eb33c95f47158f4d51a01c3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6abf133411ebf24785f43395ee4a44cfef893c571da728f57accd3ae9d299ec6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0efdd4314307276a15600e8d21f3cf5010b48ebe24710d4a7c41a080b9bee1b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0680862f9204ab39b103c2c3c2fd0d7edf65d03ac077930f9f5fb4cf5a8f3651"
    sha256 cellar: :any,                 arm64_linux:       "e60a439b480f28c5bfa9af1bec94b936bc72cc1d9c11ed8e64e7fac71f146556"
    sha256 cellar: :any,                 x86_64_linux:      "c8e439b511ee8365878c9c6a7f83ccc824e71d910a61edf96531a5ff1da793ae"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  uses_from_macos "libedit"

  deny_network_access!

  def install
    ENV["ac_cv_func_stat64"] = "no" if OS.mac? && Hardware::CPU.arm?
    system "./autogen.sh" if build.head?
    system "./configure", "--with-libedit", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    system bin/"dash", "-c", "echo Hello!"
  end
end
