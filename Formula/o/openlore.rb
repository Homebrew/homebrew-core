class Openlore < Formula
  desc "Persistent architectural memory and structural cognition for AI coding agents"
  homepage "https://github.com/clay-good/OpenLore"
  url "https://registry.npmjs.org/openlore/-/openlore-3.10.0.tgz"
  sha256 "bd5c9d323dfc7011f083a7e946fe5249a4fa0bb5533008123ed6209f7c394ca5"
  license "MIT"

  bottle do
    manifest_sha256 "955002c82d60bf9e3af15767a358ab1a6a421c30b211aaf14721e17f3868ce18"
    sha256 cellar: :any, arm64_golden_gate: "c774e4072ef8c49eab6ff01b18b97ce5b05e1e4c528f0c4b861121e13ffa487e"
    sha256 cellar: :any, arm64_tahoe:       "48571aa206af2be3aac69b2522dd8b5184b8871f85f94f4175199725b363c714"
    sha256 cellar: :any, arm64_sequoia:     "b6c9b4fcbd3a8b5ecc35a0cbeefbc2b559e6623ff97c7386058145d705081eac"
    sha256 cellar: :any, arm64_linux:       "5f6e1d02092808b249bfcca02b4babbc37e1e7177c3c91b25f820ddbe6b6b5cd"
    sha256 cellar: :any, x86_64_linux:      "eba6b524fe84e02603c86263d8e36a9e9d16d45d9ab117afdaf89c08a6746c34"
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
    assert_match "Ready for generation!", shell_output("#{bin}/openlore analyze")
    # call-graph nodes only appear when the native parser loaded
    assert_match "test.ts::foo", (testpath/".openlore/analysis/llm-context.json").read
  end
end
