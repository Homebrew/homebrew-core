class Logstalgia < Formula
  desc "Web server access log visualizer with retro style"
  homepage "https://logstalgia.io/"
  url "https://github.com/acaudwell/Logstalgia/releases/download/logstalgia-1.1.5/logstalgia-1.1.5.tar.gz"
  sha256 "028936e9f663c877d6969ad25f145c7b420797e9a3e01c6c184815ed8309f481"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/acaudwell/Logstalgia.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "6947666f4f38e410b75811df8deeb101f60f26fd8fb7eda118c3f11805d0488c"
    sha256 arm64_golden_gate: "1b3d381ba0d20580a0df1a5946c640922495599b485860a98f414317b8eb6bef"
    sha256 arm64_tahoe:       "42563b2750ce0c128f5b711eec54cfbe36be74c540da62bf41805bdef8d40980"
    sha256 arm64_sequoia:     "4c4e4000d38618b6ce7443b8c72234f81e6706cfbde3386fedfaf7e2f5be2dfc"
    sha256 arm64_linux:       "cc3517efd63996d394a13cedaa03bf983efd52b568c80a46f3e87658e50e8f08"
    sha256 x86_64_linux:      "cf1229933771c81c8a4dff51e4cbac3788cce5978d75e4be39d4dd03a21541bd"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "glm" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "boost"
  depends_on "freetype"
  depends_on "glew"
  depends_on "libpng"
  depends_on "pcre2"
  depends_on "sdl2-compat"
  depends_on "sdl2_image"

  on_linux do
    depends_on "libglvnd"
    depends_on "mesa-glu"
  end

  deny_network_access!

  def install
    ENV.cxx11 # to build with boost>=1.85

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-silent-rules",
                          "--with-boost-libdir=#{formula_opt_lib("boost")}",
                          *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_match "Logstalgia v1.", shell_output("#{bin}/logstalgia --help")
  end
end
