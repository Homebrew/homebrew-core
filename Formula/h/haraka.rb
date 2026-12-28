class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.6.0.tgz"
  sha256 "d6baeacb44b09d27b289eeec73fb17f94ef327e1a8c053bb652b6c8173bb1ecd"
  license "MIT"

  bottle do
    manifest_sha256 "33cd6ba436e9181c9cdc42e819dfbd0d80812007f964cf257c520bda9b095f6a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4f4c2c85690488d722ff17e75d2a755a5d8b2fda8782268ddc1102b32f710df3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d17da8ed424d986e29fb3c9828133748255f06592a48b26dfcc003e738a4c76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "065cadb94f875a8d8fb87bdd8698f3cd1a7be0955f0b6009bf30c7a541b59f97"
    sha256 cellar: :any,                 arm64_linux:       "27b99300866db95930846f6cd43f00f8dadd1c0a26ad5b9f142a14c267e05cfa"
    sha256 cellar: :any,                 x86_64_linux:      "84b47300e04342411b12b8ea3069ea55ae4750bc40fec13dd6e19ef5f00ab277"
  end

  depends_on "node"

  allow_network_access! :build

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
