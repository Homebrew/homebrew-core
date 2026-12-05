class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.1.0.tgz"
  sha256 "3289fb966daae77d06e7b9ca1a6b7fd0abb2073459ffa170c417cfbe6aceac3f"
  license "MIT"

  bottle do
    manifest_sha256 "e47247ad45b06d11a204c6796cd3b276d8e516978cc7a9f27d9a6f01fccae749"
    sha256 cellar: :any_skip_relocation, all: "a6aad31de5e7f0836f8b6dc1f4eb93e7fe331b02a026d86626fba132c32ece3f"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eas --version")
    assert_match "Run this command inside a project directory",
                 shell_output("#{bin}/eas diagnostics 2>&1", 1)
  end
end
