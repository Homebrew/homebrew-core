class Xplanet2 < Formula
  desc "Render planets and moons from configurable viewpoints"
  homepage "https://github.com/blogabe/xplanet-renderer"
  url "https://github.com/blogabe/xplanet-renderer/releases/download/v2.2.4/xplanet-2.2.4-source.tar.gz"
  sha256 "5db65704ac06a59a2d5e7b87f0a8700bf789035f3fcb0b60cd0803be58fd8d3a"
  license all_of: ["GPL-2.0-or-later", "MIT"]

  livecheck do
    url :homepage
    regex(/^v?(\d+(?:\.\d+){2})$/i)
  end

  depends_on "cspice" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on "jpeg-turbo"
  depends_on macos: :sequoia

  def install
    ENV["CSPICE_LIB_DIR"] = formula_opt_lib("cspice").to_s
    system "sh", "build-package.sh", libexec, "--with-cspice"
    bin.install_symlink libexec/"bin/xplanet2"
    man1.install_symlink libexec/"share/man/man1/xplanet2.1"
  end

  test do
    renderer = bin/"xplanet2"
    assert_equal (libexec/"bin/xplanet2").realpath, renderer.realpath
    version_output = shell_output("#{renderer} --version")
    assert_match "Xplanet #{version} (Rust renderer; TOML runtime)", version_output
    assert_match(/^\s+CSPICE_N\d+$/, version_output)
    assert_match "Usage: xplanet-desktop", shell_output("#{libexec}/bin/xplanet-desktop --help")
    assert_match(/^\.TH XPLANET2 1 /, (man1/"xplanet2.1").read)

    stock = libexec/"share/xplanet/earth.scene.toml"
    system renderer, "--scene", stock, "--output", testpath/"stock.png"
    assert_equal "\x89PNG\r\n\x1a\n".b, (testpath/"stock.png").binread(8)

    (testpath/"accent.marker").write "0 0 \"Accent\" color=white fontrole=accent\n"
    (testpath/"authored.toml").write <<~TOML
      schema_version = 1
      palette = "rgb.txt"
      [clock]
      utc = "2024-04-08T18:40:00Z"
      seed = 47
      [maps]
      solid_rgb = [10, 35, 91]
      [layers]
      markers = ["accent.marker"]
      [output]
      width = 192
      height = 96
      [label]
      font = "fonts/FreeMonoBold.ttf"
      offset = "+10+10"
      color_rgb = [255, 255, 255]
      size = 14
      accent_size_offset = 4
    TOML
    output = shell_output("#{renderer} --validate --scene authored.toml --project-root .")
    assert_match(/"valid"\s*:\s*true/, output)
    system renderer, "--scene", testpath/"authored.toml", "--output", testpath/"authored.png"
    assert_equal "\x89PNG\r\n\x1a\n".b, (testpath/"authored.png").binread(8)
  end
end
