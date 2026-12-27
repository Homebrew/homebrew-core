class Roll < Formula
  desc "CLI program for rolling a dice sequence"
  homepage "https://matteocorti.github.io/roll/"
  url "https://github.com/matteocorti/roll/releases/download/v2.8.0/roll-2.8.0.tar.gz"
  sha256 "4ef5463b4e2b39fb1027a1d7f6d3ee5fae863c84d1657e79cc548a03b760a110"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "779f5b4744f4879bee5b85eb91d45731000d82a3345426799e56533f5fa244d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "776295820681e5598d3a38d2323439e3087e29fb319f75e4c4952754dae4f2b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e2d4a11440a065cd2eaf86b2f1b5e2d9f2fe7abf353832f21a0d611a425d54c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "330671353d09c6ad1ff01114141f085ef6fa5436ff7f6eb76d0c603307818cfd"
    sha256 cellar: :any,                 arm64_linux:       "9b38064a983546bf6eac55daea692519f5e5eac5be9c30bb6ab291b22fa60f5f"
    sha256 cellar: :any,                 x86_64_linux:      "9d4e77a4a3de7bb57038693108d0629345e0e7f146347d895801794fd418fefe"
  end

  head do
    url "https://github.com/matteocorti/roll.git", branch: "master"
    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  on_macos do
    depends_on "pkgconf" => :build
  end

  deny_network_access!

  def install
    system "./regen.sh" if build.head?
    system "./configure", "--disable-debug", "--disable-dependency-tracking",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    system bin/"roll", "1d6"
  end
end
