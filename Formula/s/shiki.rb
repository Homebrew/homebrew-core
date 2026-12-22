class Shiki < Formula
  desc "Beautiful yet powerful syntax highlighter"
  homepage "https://shiki.style/"
  url "https://registry.npmjs.org/@shikijs/cli/-/cli-4.7.0.tgz"
  sha256 "fc66e47210f6878fc47769ca353a78f3e202b91c1fa2e3d05952c0f4079ddb50"
  license "MIT"

  bottle do
    manifest_sha256 "158b9c804d18e5b660c0cbb7b0a22a58053921d45aa62f775feedee18b8a4d91"
    sha256 cellar: :any_skip_relocation, all: "f5df382426b5bed5a4ce73ea9757659f8bf6abf74a9815d5688b92ef26ac940c"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shiki --version")

    (testpath/"test.txt").write <<~TXT
      Hello, world!
    TXT

    assert_match "Hello, world!", shell_output("#{bin}/shiki #{testpath}/test.txt")
  end
end
