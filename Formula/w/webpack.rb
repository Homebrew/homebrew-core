class Webpack < Formula
  desc "Bundler for JavaScript and friends"
  homepage "https://webpack.js.org/"
  url "https://registry.npmjs.org/webpack/-/webpack-5.114.2.tgz"
  sha256 "08584e0b7cf0e8b060f8ee883db4ad46bf79126cdd9788b5ddfd3cfc6f0972db"
  license "MIT"
  head "https://github.com/webpack/webpack.git", branch: "main"

  bottle do
    manifest_sha256 "cba3e995edcfb097a8c8966dd38dc151cbb288700c71831ba88a70bbcf09060e"
    sha256 cellar: :any_skip_relocation, all: "59ad0a6243fd42482164842775f84b27cd8a8b89ee34d2b3106e357dfe5d791f"
  end

  depends_on "node"

  resource "webpack-cli" do
    url "https://registry.npmjs.org/webpack-cli/-/webpack-cli-7.3.3.tgz"
    sha256 "2816776f9c9103da44b40a6d2d37f133242e6194e37ec5dc929b22aa1450375a"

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
