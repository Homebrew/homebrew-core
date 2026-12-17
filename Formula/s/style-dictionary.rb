class StyleDictionary < Formula
  desc "Build system for creating cross-platform styles"
  homepage "https://styledictionary.com"
  url "https://registry.npmjs.org/style-dictionary/-/style-dictionary-5.8.1.tgz"
  sha256 "f7724c9946a575dfdd5278253f463f7089334a605fcb735833b96c790c9c2c4a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "906bf6b43c699c9f9fe6b79fca8c39f31185d590e1d02e813d7794452197467c"
    sha256 cellar: :any_skip_relocation, all: "1c12a49bd91dd3dddcbb4f44bac9507dcfab81ebf8a144c44277bf500343cf42"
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
