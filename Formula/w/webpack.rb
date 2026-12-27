class Webpack < Formula
  desc "Bundler for JavaScript and friends"
  homepage "https://webpack.js.org/"
  url "https://registry.npmjs.org/webpack/-/webpack-5.114.3.tgz"
  sha256 "625bcb985245599960f4541c8f3c1e1fe768070c70cb71ef2e5ec83cfd7a9788"
  license "MIT"
  head "https://github.com/webpack/webpack.git", branch: "main"

  bottle do
    manifest_sha256 "53a754f82eff307976f42dede40ad003c2b55ac2928777b82f95ddc037378070"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21d7ef821f07d3d27d43715fab795ac85abef7a675e849d8d4a0eff2b322240f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21d7ef821f07d3d27d43715fab795ac85abef7a675e849d8d4a0eff2b322240f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21d7ef821f07d3d27d43715fab795ac85abef7a675e849d8d4a0eff2b322240f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ef10b042c9156dd524149b65bead95c6e0bebba5547bd0533455c971672a5b90"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ef10b042c9156dd524149b65bead95c6e0bebba5547bd0533455c971672a5b90"
  end

  depends_on "node"

  resource "webpack-cli" do
    url "https://registry.npmjs.org/webpack-cli/-/webpack-cli-7.3.4.tgz"
    sha256 "9ce2c14ba0a7f9eae2af0f8c71d5ba1a4731134c7fd6a4647915a4775cb0bbe6"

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
