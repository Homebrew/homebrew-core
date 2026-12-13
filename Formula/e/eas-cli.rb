class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.3.1.tgz"
  sha256 "c0f229c7af0372a460956ba46d0bca6492e3268fb686988afc007b8bedfe2cfb"
  license "MIT"

  bottle do
    manifest_sha256 "267e622206d3423cd8b959a113af55d0df6a3490c9e5c41bac2253cb808e072c"
    sha256 cellar: :any_skip_relocation, all: "c65826dd7b5e009bf38fa7e07c15ba7b01a78d5220c7e62ed7098d0fb8e6cf42"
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
