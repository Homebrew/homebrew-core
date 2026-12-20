class Mplayer < Formula
  desc "UNIX movie player"
  homepage "https://mplayerhq.hu/"
  license all_of: ["GPL-2.0-only", "GPL-2.0-or-later"]
  revision 2
  compatibility_version 1

  stable do
    url "https://mplayerhq.hu/MPlayer/releases/MPlayer-1.5.tar.xz"
    sha256 "650cd55bb3cb44c9b39ce36dac488428559799c5f18d16d98edb2b7256cbbf85"

    # Fix bundled FFmpeg build with binutils >= 2.41.
    patch do
      url "https://github.com/FFmpeg/FFmpeg/commit/effadce6c756247ea8bae32dc13bb3e6f464f0eb.patch?full_index=1"
      sha256 "9800c708313da78d537b61cfb750762bb8ad006ca9335b1724dbbca5669f5b24"
      directory "ffmpeg"
    end
  end

  livecheck do
    url "https://mplayerhq.hu/design7/dload.html"
    regex(/href=.*?MPlayer[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "5c6d318d16762a4500fce5a6a934097aab37d7b5ef04367578e9266a83371ff8"
    sha256 cellar: :any, arm64_golden_gate: "13b7bcf0f9e85cc39d6a224303088f22a0c7ac449c7f3a8bf55175b842f6ec74"
    sha256 cellar: :any, arm64_tahoe:       "c73ba8cde4738cc35ba9355e7930e5b79113b6894040b91e98d4359d9e1f33c0"
    sha256 cellar: :any, arm64_sequoia:     "f714d96cf80bcc2d5ebe33933da98bbad1846105f221f9dd910d9f3ad0d5a0b6"
    sha256 cellar: :any, arm64_linux:       "830c498fd98fbeb59c0983d70840ad1963f6a47375bb48636cbff5f2d3c3bd4c"
    sha256 cellar: :any, x86_64_linux:      "a91f63a53fe6b883dfd002fddd588e0b01028268f5b08f6dcfed4a76001dcee3"
  end

  head do
    url "svn://svn.mplayerhq.hu/mplayer/trunk"

    # When building SVN, configure prompts the user to pull FFmpeg from git.
    # Don't do that.
    patch :DATA
  end

  depends_on "pkgconf" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "jpeg-turbo"
  depends_on "libcaca"
  depends_on "libpng"

  uses_from_macos "bzip2"
  uses_from_macos "libxml2"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def install
    # Work around build failure with newer Clang
    if DevelopmentTools.clang_build_version >= 1500
      ENV.append_to_cflags "-Wno-int-conversion -Wno-incompatible-function-pointer-types"
    end

    # Fix x86_64 detection used to apply a workaround.
    # TODO: Remove on the next release as code was removed.
    # Issue ref: https://trac.mplayerhq.hu/ticket/2383
    inreplace "libvo/osx_objc_common.m", " defined(x86_64)", " defined(__x86_64__)" if build.stable?

    # we disable cdparanoia because homebrew's version is hacked to work on macOS
    # and mplayer doesn't expect the hacks we apply. So it chokes. Only relevant
    # if you have cdparanoia installed.
    # Specify our compiler to stop ffmpeg from defaulting to gcc.
    args = %W[
      --cc=#{ENV.cc}
      --host-cc=#{ENV.cc}
      --disable-cdparanoia
      --prefix=#{prefix}
      --disable-x11
      --enable-caca
      --enable-freetype
      --disable-libbs2b
    ]
    args << "--yasm=nasm" if Hardware::CPU.intel?

    system "./configure", *args
    system "make"
    system "make", "install"
  end

  test do
    system bin/"mplayer", "-ao", "null", "/System/Library/Sounds/Glass.aiff"
  end
end

__END__
diff --git a/configure b/configure
index addc461..3b871aa 100755
--- a/configure
+++ b/configure
@@ -1517,8 +1517,6 @@ if test -e ffmpeg/mp_auto_pull ; then
 fi

 if test "$ffmpeg_a" != "no" && ! test -e ffmpeg ; then
-    echo "No FFmpeg checkout, press enter to download one with git or CTRL+C to abort"
-    read tmp
     if ! git clone -b $FFBRANCH --depth 1 git://source.ffmpeg.org/ffmpeg.git ffmpeg ; then
         rm -rf ffmpeg
         echo "Failed to get a FFmpeg checkout"
