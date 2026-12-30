class Msitools < Formula
  desc "Windows installer (.MSI) tool"
  homepage "https://wiki.gnome.org/msitools"
  url "https://download.gnome.org/sources/msitools/0.107/msitools-0.107.tar.xz"
  sha256 "c20fb97000cc35051731e914a9bb22942bd9cc8a335bfc3651a8f8234c8022fe"
  license "LGPL-2.1-or-later"

  # msitools doesn't seem to use the GNOME version scheme, so we have to
  # loosen the default `Gnome` strategy regex to match the latest version.
  livecheck do
    url :stable
    regex(/msitools[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "1ab202a072bd1a349ba06cb340eb920cc169fa83c751a19563cb89dd0f9e9538"
    sha256 arm64_golden_gate: "a491d79c51ae42a42222f3b09bd44f56edb835e13a5feffc3770d83f146673f9"
    sha256 arm64_tahoe:       "a64923f420d5e688ec5991c5d88ec4f3cacc7a6473bb7915d24060c9d5364dec"
    sha256 arm64_sequoia:     "0ab2f551b58f92f606efe39d262cb6b9a2111b4423058a47879ede8e073d469c"
    sha256 arm64_linux:       "cbf02d1ff324950fa01b6b299640882517ef038903957dc86bf66151b3831386"
    sha256 x86_64_linux:      "5b41795605908b69b9f7f3c04af239b310c29d65fb0b9ab079b29f8d97357a0b"
  end

  depends_on "bison" => :build
  depends_on "gettext" => :build
  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "vala" => :build
  depends_on "gcab"
  depends_on "glib"
  depends_on "libgsf"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dintrospection=true", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    # wixl-heat: make an xml fragment
    assert_match "<Fragment>", pipe_output("#{bin}/wixl-heat --prefix test", nil, 0)

    # wixl: build two installers
    1.upto(2) do |i|
      (testpath/"test#{i}.txt").write "abc"
      (testpath/"installer#{i}.wxs").write <<~XML
        <?xml version="1.0"?>
        <Wix xmlns="http://schemas.microsoft.com/wix/2006/wi">
           <Product Id="*" UpgradeCode="DADAA9FC-54F7-4977-9EA1-8BDF6DC73C7#{i}"
                    Name="Test" Version="1.0.0" Manufacturer="BigCo" Language="1033">
              <Package InstallerVersion="200" Compressed="yes" Comments="Windows Installer Package"/>
              <Media Id="1" Cabinet="product.cab" EmbedCab="yes"/>

              <Directory Id="TARGETDIR" Name="SourceDir">
                 <Directory Id="ProgramFilesFolder">
                    <Directory Id="INSTALLDIR" Name="test">
                       <Component Id="ApplicationFiles" Guid="52028951-5A2A-4FB6-B8B2-73EF49B320F#{i}">
                          <File Id="ApplicationFile1" Source="test#{i}.txt"/>
                       </Component>
                    </Directory>
                 </Directory>
              </Directory>

              <Feature Id="DefaultFeature" Level="1">
                 <ComponentRef Id="ApplicationFiles"/>
              </Feature>
           </Product>
        </Wix>
      XML
      system bin/"wixl", "-o", "installer#{i}.msi", "installer#{i}.wxs"
      assert_path_exists testpath/"installer#{i}.msi"
    end

    # msidiff: diff two installers
    lines = shell_output("#{bin}/msidiff --list installer1.msi installer2.msi 2>/dev/null").split("\n")
    assert_equal "-Program Files/test/test1.txt", lines[-2]
    assert_equal "+Program Files/test/test2.txt", lines[-1]

    # msiinfo: show info for an installer
    out = shell_output("#{bin}/msiinfo suminfo installer1.msi")
    assert_match(/Author: BigCo/, out)

    # msiextract: extract files from an installer
    mkdir "files"
    system bin/"msiextract", "--directory", "files", "installer1.msi"
    assert_equal (testpath/"test1.txt").read,
                 (testpath/"files/Program Files/test/test1.txt").read

    # msidump: dump tables from an installer
    mkdir "idt"
    system bin/"msidump", "--directory", "idt", "installer1.msi"
    assert_path_exists testpath/"idt/File.idt"

    # msibuild: replace a table in an installer
    system bin/"msibuild", "installer1.msi", "-i", "idt/File.idt"
  end
end
