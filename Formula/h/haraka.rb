class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.2.tgz"
  sha256 "e798b72df4ae1366424efd575c843176c07b4e0a2ee5739ab9c882468ae51fa3"
  license "MIT"

  bottle do
    manifest_sha256 "e706afadddf3cc6e4223f09c1426551ed3c71f4918881446a8e36ff8293580fd"
    sha256 cellar: :any_skip_relocation, all: "2c8ebba3cdf9a4faae519506889fe1de9f7fdff7d94fe30945efba92c636fb6a"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    cd libexec/"lib/node_modules/Haraka/node_modules/haraka-plugin-syslog" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/haraka --version")

    system bin/"haraka", "--install", testpath/"config"
    assert_path_exists testpath/"config/README"

    output = shell_output("#{bin}/haraka --list")
    assert_match "plugins/auth", output
  end
end
