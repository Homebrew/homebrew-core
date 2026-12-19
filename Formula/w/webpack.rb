class Webpack < Formula
  desc "Bundler for JavaScript and friends"
  homepage "https://webpack.js.org/"
  url "https://registry.npmjs.org/webpack/-/webpack-5.114.1.tgz"
  sha256 "b56e6ef5b9658b56984fd9a02fcb35fbc226edb38155165cab8e8cdfbc752a4c"
  license "MIT"
  head "https://github.com/webpack/webpack.git", branch: "main"

  bottle do
    manifest_sha256 "7dfe6c18083d0fd1d57971818690ea97d319d7acbcd078467403f1025dac33a2"
    sha256 cellar: :any_skip_relocation, all: "fbf1a3dbea22a95d9940cad676e6988854e43b73b428f54a39bf9d04a193d382"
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
