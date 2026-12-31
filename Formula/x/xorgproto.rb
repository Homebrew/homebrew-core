class Xorgproto < Formula
  desc "X.Org: Protocol Headers"
  homepage "https://www.x.org/"
  url "https://xorg.freedesktop.org/archive/individual/proto/xorgproto-2026.2.tar.gz"
  sha256 "0e015dd622e1e06fc6dade914623a4ab3438e2010d7462ac9b920b0b07de1ac1"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/href=.*?xorgproto[._-]v?(\d+\.\d+(?:\.([0-8]\d*?)?\d(?:\.\d+)*)?)\.t/i)
  end

  bottle do
    manifest_sha256 "2c703a233af0dc6b8e1217dbc0acab9e33d275e74f895430f93bcf6b1f1f9288"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92609863a6febb610fde4a9dcf9f19d1771d239e17217932c455667337de9be2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92609863a6febb610fde4a9dcf9f19d1771d239e17217932c455667337de9be2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92609863a6febb610fde4a9dcf9f19d1771d239e17217932c455667337de9be2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c008bfb35bd7a9f0cc37bae7e3b8bb1febb94b91dae4fd2249f3fd1ee4483557"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c008bfb35bd7a9f0cc37bae7e3b8bb1febb94b91dae4fd2249f3fd1ee4483557"
  end

  depends_on "pkgconf" => [:build, :test]
  depends_on "util-macros" => :build

  deny_network_access!

  def install
    args = %W[
      --sysconfdir=#{etc}
      --localstatedir=#{var}
      --disable-silent-rules
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    assert_equal "-I#{include}", shell_output("pkg-config --cflags xproto").chomp
    assert_equal "-I#{include}/X11/dri", shell_output("pkg-config --cflags xf86driproto").chomp
  end
end
