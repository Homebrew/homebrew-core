class Openlore < Formula
  desc "Persistent architectural memory and structural cognition for AI coding agents"
  homepage "https://github.com/clay-good/OpenLore"
  url "https://registry.npmjs.org/openlore/-/openlore-3.11.0.tgz"
  sha256 "96d1859d497fb1d2502dcd668b64eb0ae605f0677ec2b6e4dbdc99e844a52a32"
  license "MIT"

  bottle do
    manifest_sha256 "6834568b2585cd004c95cc3017202a37369b2fa2f34911b07c1d44ee5593538a"
    sha256 cellar: :any, arm64_golden_gate: "977004938d4f5bca57fe81b1c6f51ccf68e01b8c3a4de91a9f734415221138f2"
    sha256 cellar: :any, arm64_tahoe:       "26b4dad2c7cf688bbb846f3b1961540f42745a82556ba9c76b9b1522f3dc8d90"
    sha256 cellar: :any, arm64_sequoia:     "9efe4f7279f1c19255952349504f0d3b20e6543af19f1e7a7f042bace601b849"
    sha256 cellar: :any, arm64_linux:       "a0d214cf043dac2ea566135887daad7d6188146d9da5f28f3aea38f6150547f9"
    sha256 cellar: :any, x86_64_linux:      "9fd9d7ff8b3b509bd899217df94b75072b80ed53f096327989a2be917c967f5a"
  end

  depends_on "node"

  on_macos do
    depends_on arch: :arm64 # missing `onnxruntime` prebuilt binaries
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/openlore/node_modules"
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : "arm64"

    # Prebuilds are unreliable (x86_64 mislabeled as linux-arm64); rebuild from source
    inreplace node_modules/"tree-sitter/binding.gyp", "c++17", "c++20" # node 26 headers require C++20
    rm_r node_modules.glob("**/prebuilds")
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    cd libexec/"lib/node_modules/openlore" do
      node_modules.glob("{*,*/node_modules/*}/binding.gyp")
                  .each { |gyp| system "npm", "rebuild", gyp.parent.basename.to_s }
    end

    # Keep only the native `onnxruntime-node` binaries, which `@lancedb/lancedb` also nests
    node_modules.glob("**/onnxruntime-node/bin/*/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != os }
    node_modules.glob("**/onnxruntime-node/bin/*/*/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != arch }

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openlore --version")
    assert_match "<!-- BEGIN OPENLORE", shell_output("#{bin}/openlore install --dry-run 2>&1")
    assert_match "Node.js version", shell_output("#{bin}/openlore doctor")

    node_modules = libexec/"lib/node_modules/openlore/node_modules"
    system formula_opt_bin("node")/"node", "-e",
           "require('#{node_modules}/tree-sitter'); require('#{node_modules}/onnxruntime-node')"

    (testpath/"test.ts").write("function foo() { bar(); } function bar() {}")
    assert_match "Initialization Complete", shell_output("yes | #{bin}/openlore init")
    assert_match "Index ready.", shell_output("#{bin}/openlore analyze")
    # call-graph nodes only appear when the native parser loaded
    assert_match "test.ts::foo", (testpath/".openlore/analysis/llm-context.json").read
  end
end
