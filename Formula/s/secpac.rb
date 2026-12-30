class Secpac < Formula
  desc "Secure Environment Config and Protected Access Controller CLI"
  homepage "https://github.com/Aarham-Super/secpac"
  url "https://registry.npmjs.org/secpac/-/secpac-1.1.4.tgz"
  sha256 "adc83f6530cf3493e5640ba0cecdbc3eeda89fc1bc13fe1aa0243fb0733b6a8e"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    assert_match "secpac", shell_output("#{bin}/secpac --help")
  end
end
