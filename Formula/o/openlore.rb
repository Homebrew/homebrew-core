class Openlore < Formula
  desc "Persistent architectural memory and structural cognition for AI coding agents"
  homepage "https://github.com/clay-good/OpenLore"
  url "https://registry.npmjs.org/openlore/-/openlore-3.11.1.tgz"
  sha256 "9e6aaa590191ae5d342231bbddac3d0683c94c9cbbdf8c279acff314588bb21c"
  license "MIT"

  bottle do
    manifest_sha256 "da5731355a0e74a9a79f4be1ae690c60055153876208c47100fca51194a1d463"
    sha256 cellar: :any, arm64_golden_gate: "5e251efd0f730b0008ff5612e1f7afaae1a4427d485b791d85c9cc2dbfb238a4"
    sha256 cellar: :any, arm64_tahoe:       "942120f2b408a62ed4b74ee2bf0bae85b3a3ef72028332bbf99d92b746a43dc5"
    sha256 cellar: :any, arm64_sequoia:     "e17bbf803c1c8c36d19a58112f653dc84b31a47fa64fbce323ebd7127cc0ce62"
    sha256 cellar: :any, arm64_linux:       "3459a1c68a7b4170381f9680e2adcbd6b2916f631ad23d6a277d154af39fc4cd"
    sha256 cellar: :any, x86_64_linux:      "088646fcfd481a588c208ae2c026f1c7dd522e4e1f8441fc25df6cb85145c089"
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
