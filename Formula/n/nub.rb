class Nub < Formula
  desc "Fast TypeScript runtime and package manager that augments Node"
  homepage "https://nubjs.com"
  url "https://github.com/nubjs/nub/archive/refs/tags/v0.11.8.tar.gz"
  sha256 "23d980c402d52c65369c4ef2b5db0c482ae546421d6c7f0f8e46ae8aa8fd06c0"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+\.\d+\.\d+)$/i)
  end

  bottle do
    manifest_sha256 "f199fa46dc856d0e3ab5474649bee6d3a74b1b79089bd1b342146655bd7ff45d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c20bbd0c2e6835e33f8898410bb253389d358d0e19f863c5d6974375f9038316"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d6a2014a3947f1b166401d9a74b842a8060dee9f480a233d599b4f06b7af4b33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "27231c3500fd17792e1cf35389e7d74173a4ed2380de7d3f5a3b7cbab1c0a45a"
    sha256 cellar: :any,                 arm64_linux:       "7af2411a594851ccc41579a4405b92ebb0cd3d13d134a4c51e7c54408eba17e1"
    sha256 cellar: :any,                 x86_64_linux:      "f3f781104e274240c07a5796285b4e9f40c90c0902d7d72a5297efa32f527fb4"
  end

  depends_on "cmake" => :build
  depends_on "node" => [:build, :test]
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "crates/nub-native/Cargo.toml"
    # `runtime` has no package.json, so npm resolves up to the repository root
    # either way. Install there, where package-lock.json pins the versions.
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    # The `embed-runtime` feature tars `runtime` into the binary, and the tree that
    # binary extracts at runtime has no parent node_modules to resolve through. Copy
    # in the packages that tree loads: the transpile helpers and the web API
    # polyfills. Without them the build still succeeds, but the binary fails to run
    # any file that needs a helper and silently drops Temporal, URLPattern and
    # Float16Array on Node versions that lack them natively.
    %w[
      @js-temporal/polyfill
      @oxc-project/runtime
      @petamoriken/float16
      jsbi
      urlpattern-polyfill
    ].each do |dep|
      (buildpath/"runtime/node_modules"/dep).dirname.mkpath
      cp_r buildpath/"node_modules"/dep, buildpath/"runtime/node_modules"/dep
    end

    cd "crates/nub-native" do
      cargo_args = std_cargo_args.reject { |arg| arg["--root"] || arg["--path"] }
      system "cargo", "build", "--release", "--lib", *cargo_args
    end
    mkdir_p "runtime/addons"
    cp shared_library("target/release/libnub_native"), "runtime/addons/nub-native.node"

    system "cargo", "install", *std_cargo_args(path: "crates/nub-cli", features: ["embed-runtime"])
    bin.install_symlink bin/"nub" => "nubx"
    bin.install_symlink bin/"nub" => "nubr"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nub --version")
    assert_match "Usage: nub nubx", shell_output("#{bin}/nubx --help")
    assert_equal version.to_s, shell_output("#{bin}/nubr --version").strip

    (testpath/"package.json").write <<~JSON
      {
        "name": "test-app",
        "version": "1.0.0"
      }
    JSON

    # Transpile a file that pulls a helper out of the vendored runtime node_modules.
    # Legacy decorators are down-levelled on every Node version, so this covers the
    # embedded runtime whichever Node is on PATH.
    (testpath/"tsconfig.json").write <<~JSON
      {"compilerOptions": {"experimentalDecorators": true, "emitDecoratorMetadata": true}}
    JSON
    (testpath/"decorated.ts").write <<~TYPESCRIPT
      function log(target: any, key: string, descriptor: PropertyDescriptor) { return descriptor; }
      class Greeter { @log greet(): string { return "hello nub"; } }
      console.log(new Greeter().greet());
    TYPESCRIPT
    assert_equal "hello nub", shell_output("#{bin}/nub decorated.ts").strip

    system bin/"nub", "config", "set", "registry", "https://registry.npmjs.org"
    assert_match "https://registry.npmjs.org", shell_output("#{bin}/nub config get registry")
  end
end
