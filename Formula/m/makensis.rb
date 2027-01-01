class Makensis < Formula
  desc "System to create Windows installers"
  homepage "https://nsis.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/nsis/NSIS%203/3.13/nsis-3.13-src.tar.bz2"
  sha256 "a8ffe024602d46b6d766f9e1ce30c324ad2a24daeacd3efc2642d436a0c157ac"
  license "Zlib"

  bottle do
    rebuild 1
    manifest_sha256 "f561f9fdbc4da641730c2672e8dc4f807d1bd9aa69b0f5fedadce3e2686d8377"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92380b7c280213f558d6070b891a5645dc7856102efdc69e28d6a752e530db3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f959093dbe4757492b1b96c8086f76937dda370570e83abd6e8cdd812cad5bfd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2c84f8850c67d3a4a4b592af45cd359137fb58b161820e6af53f407a85b62ee"
    sha256 cellar: :any,                 arm64_linux:       "133df9b6474ea83eb2e13af561b40f9b48e672d1c5e773802c2fb7426b530cb5"
    sha256 cellar: :any,                 x86_64_linux:      "5e986e97f762cbb39a05169a1b0e3a8c0ac89c5e9331f061ff209089e9d79c1f"
  end

  depends_on "mingw-w64" => :build
  depends_on "scons" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "nsis" do
    url "https://downloads.sourceforge.net/project/nsis/NSIS%203/3.13/nsis-3.13.zip"
    sha256 "ba63dffc4410ee89193e1cb5a41989991bd77c61068da17e3156d136b7b0b3d8"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def install
    if OS.linux?
      ENV.append_to_cflags "-I#{formula_opt_include("zlib-ng-compat")}"
      ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath}"
    end

    args = [
      "CC=#{ENV.cc}",
      "CXX=#{ENV.cxx}",
      "NSIS_CONFIG_CONST_DATA_PATH=no",
      # Don't build precompiled binaries
      "SKIPMISC=all",
      "SKIPPLUGINS=all",
      "SKIPSTUBS=all",
      "SKIPUTILS=all",
      # Don't strip, see https://github.com/Homebrew/homebrew/issues/28718
      "STRIP=0",
      "VERSION=#{version}",
      # Scons dependency disables superenv in brew
      "APPEND_CCFLAGS=#{ENV.cflags}",
      "APPEND_LINKFLAGS=#{ENV.ldflags}",
    ]

    system "scons", "makensis", *args
    (share/"nsis").install resource("nsis")
    (share/"nsis/Bin").install "build/urelease/makensis/makensis"
    # Use the real path to locate the stubs even when called through a symlink on macOS.
    bin.write_exec_script share/"nsis/Bin/makensis"
  end

  test do
    # Workaround for https://sourceforge.net/p/nsis/bugs/1165/
    ENV["LANG"] = "en_GB.UTF-8"
    %w[COLLATE CTYPE MESSAGES MONETARY NUMERIC TIME].each do |lc_var|
      ENV["LC_#{lc_var}"] = "en_GB.UTF-8"
    end

    system bin/"makensis", "-VERSION"
    system bin/"makensis", "#{share}/nsis/Examples/bigtest.nsi", "-XOutfile /dev/null"
  end
end
