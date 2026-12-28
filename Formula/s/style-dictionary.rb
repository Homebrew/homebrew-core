class StyleDictionary < Formula
  desc "Build system for creating cross-platform styles"
  homepage "https://styledictionary.com"
  url "https://registry.npmjs.org/style-dictionary/-/style-dictionary-5.8.1.tgz"
  sha256 "f7724c9946a575dfdd5278253f463f7089334a605fcb735833b96c790c9c2c4a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "bc0ed0036562c76d4505efa1c709fe9d9ea53d53aeadcca43b75100b3a04f7ac"
    sha256 cellar: :any_skip_relocation, all: "a12ba61827de0772ba530a0e977dc6bc0bb3a3c2a1f0e32adbe31e6d1e75afa5"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build an `:all` bottle by removing example files
    examples = libexec/"lib/node_modules/style-dictionary/examples"
    rm %w[
      advanced/create-react-native-app/android/app/proguard-rules.pro
      complete/android/demo/proguard-rules.pro
    ].map { |file| examples/file }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/style-dictionary --version")

    output = shell_output("#{bin}/style-dictionary init basic")
    assert_match "Source style dictionary starter files created!", output
    assert_path_exists testpath/"config.json"

    output = shell_output("#{bin}/style-dictionary build")
    assert_match "✔︎ build/css/_variables.css", output
    assert_path_exists testpath/"build/css/_variables.css"
  end
end
