class Webpack < Formula
  desc "Bundler for JavaScript and friends"
  homepage "https://webpack.js.org/"
  url "https://registry.npmjs.org/webpack/-/webpack-5.114.4.tgz"
  sha256 "9154048cee82a8b8e268ed82dda55d5c80271590a07d7e572e2120075eeb088e"
  license "MIT"
  head "https://github.com/webpack/webpack.git", branch: "main"

  bottle do
    manifest_sha256 "90d29c5503474ec355023f24707cb56d29b015054c14edbe865ab49dccd6e2d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "34ea0b490d04a827e9c14f856d86c7074b32ebabd15a86b7d06213b15c1b8cc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "34ea0b490d04a827e9c14f856d86c7074b32ebabd15a86b7d06213b15c1b8cc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34ea0b490d04a827e9c14f856d86c7074b32ebabd15a86b7d06213b15c1b8cc3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "14f6ba078ec69afd40ededd484cffa8001c975aab8dcfe2fed8d6755e79d2082"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "14f6ba078ec69afd40ededd484cffa8001c975aab8dcfe2fed8d6755e79d2082"
  end

  depends_on "node"

  resource "webpack-cli" do
    url "https://registry.npmjs.org/webpack-cli/-/webpack-cli-8.0.0.tgz"
    sha256 "c7a4d34c2fa95dce5606daf99295eef900d130a3be4f41beeed73de7f8a5c02c"

    livecheck do
      url :url
    end
  end

  allow_network_access! :build

  def install
    (buildpath/"node_modules/webpack").install Dir["*"]
    buildpath.install resource("webpack-cli")

    cd buildpath/"node_modules/webpack" do
      system "npm", "install", *std_npm_args(prefix: false), "--force"
    end

    # declare webpack as a bundledDependency of webpack-cli
    pkg_json = JSON.parse(File.read("package.json"))
    pkg_json["dependencies"]["webpack"] = version
    pkg_json["bundleDependencies"] = ["webpack"]
    File.write("package.json", JSON.pretty_generate(pkg_json))

    system "npm", "install", *std_npm_args

    bin.install_symlink libexec.glob("bin/*")
    bin.install_symlink libexec/"bin/webpack-cli" => "webpack"
  end

  test do
    (testpath/"index.js").write <<~JS
      function component() {
        const element = document.createElement('div');
        element.innerHTML = 'Hello webpack';
        return element;
      }

      document.body.appendChild(component());
    JS

    system bin/"webpack", "bundle", "--mode=production", testpath/"index.js"
    assert_match "document.createElement(`div`)", (testpath/"dist/main.js").read
  end
end
