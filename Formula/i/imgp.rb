class Imgp < Formula
  include Language::Python::Shebang

  desc "High-performance CLI batch image resizer & rotator"
  homepage "https://github.com/jarun/imgp"
  url "https://github.com/jarun/imgp/archive/refs/tags/v3.0.tar.gz"
  sha256 "8d11fc1969ec908b996e04d2d266137fa167221152d2a9e4197308393b41bf03"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "044a506375efcae88d6b64c3d9fc081e9eef068d25d876bf3d07dad32bc2c594"
    sha256 cellar: :any_skip_relocation, all: "0cd08bc8a29bfaa490333b1ecd1053c0232d71548430c84ca931005e8583948b"
  end

  depends_on "pillow"
  depends_on "python@3.15"

  pypi_packages exclude_packages: "pillow"

  deny_network_access!

  def install
    rewrite_shebang detected_python_shebang, "imgp"
    system "make", "install", "PREFIX=#{prefix}"

    bash_completion.install "auto-completion/bash/imgp-completion.bash" => "imgp"
    fish_completion.install "auto-completion/fish/imgp.fish"
    zsh_completion.install "auto-completion/zsh/_imgp"
  end

  test do
    cp test_fixtures("test.png"), "test.png"
    system bin/"imgp", "-x", "50", "test.png"
    assert_path_exists testpath/"test_IMGP.png"

    assert_match version.to_s, shell_output("#{bin}/imgp --help 2>&1")
  end
end
