# frozen_string_literal: true

# Installs the Ghostty shader picker and its bundled effects.
class GhosttyShaders < Formula
  desc "Keyboard-driven shader picker for Ghostty"
  homepage "https://github.com/pradipchjana/ghostty-shaders"
  url "https://github.com/pradipchjana/ghostty-shaders/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "2ceb08141607a6d629e4063550a90b944d1147d80c12ca67d7e03f64ebba5490"
  license "MIT"

  depends_on macos: :ventura
  depends_on "python@3.14"

  def install
    libexec.install "ghostty-shaders", "preview.py", "shader_library.py",
                    "shader_renderer.py"
    libexec.install "shaders"

    (bin/"ghostty-shaders").write_env_script(
      libexec/"ghostty-shaders",
      PATH: "#{formula_opt_bin("python@3.14")}:${PATH}",
    )
  end

  def caveats
    <<~EOS
      Ghostty 1.3.1 or later must be installed separately.
      Run `ghostty-shaders` from within Ghostty.
    EOS
  end

  test do
    assert_match "Keyboard picker for Ghostty shaders",
                 shell_output("#{bin}/ghostty-shaders --help")
    assert_path_exists libexec/"shaders/boo.glsl"
  end
end
