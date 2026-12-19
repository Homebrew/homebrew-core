class Webpack < Formula
  desc "Bundler for JavaScript and friends"
  homepage "https://webpack.js.org/"
  url "https://registry.npmjs.org/webpack/-/webpack-5.114.0.tgz"
  sha256 "832f68098fcee9d9567d5f82efde2e355b7bf407d4df89e8f02ce03062c0103f"
  license "MIT"
  head "https://github.com/webpack/webpack.git", branch: "main"

  bottle do
    manifest_sha256 "89cc22e5e883dc071c63766ce6fb7bcb92c58bb761f209aef9bda48d32b95cfb"
    sha256 cellar: :any_skip_relocation, all: "6c4b028b8e1d678681a08d17c238edbbcaefe70da62f69438521ae97f097f9c4"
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
