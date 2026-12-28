class Typescript < Formula
  desc "Language for application scale JavaScript development"
  homepage "https://www.typescriptlang.org/"
  url "https://github.com/microsoft/TypeScript/archive/refs/tags/v7.1.2.tar.gz"
  sha256 "d6b2903e9ba50144a3d5580bdc9d59e80f0a0534574f4afee94088574b727fca"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2b2635a2b99b4f5fdadbe7f1c267f641d8005a11e2c8ef2f7dcaf5cd30797963"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "964fe53952a04ee3aac60d103c916a2b4a7950fb22df0a26cb32dba869ecc11a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "964fe53952a04ee3aac60d103c916a2b4a7950fb22df0a26cb32dba869ecc11a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "964fe53952a04ee3aac60d103c916a2b4a7950fb22df0a26cb32dba869ecc11a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "70579d35e03bc5b851e338aef8398257df7f99b1ad3791c99b730b20dff559a2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6a18fc102360e5188be0b2f2868b1321291d6b28b4050c2c03bbe3ed23689191"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    # codegen records up-to-date outputs under `os.tmpdir()`; share it with `install`
    ENV["TMPDIR"] = buildpath/"tmp"
    system "go", "mod", "download", "-C", "tsc"
    system "npm", "ci", "--ignore-scripts"
    # the build's codegen resolves dprint plugins from the npm registry at
    # runtime; run it once here to populate dprint's plugin cache
    system "npm", "run", "generate"
  end

  def install
    ENV["TMPDIR"] = buildpath/"tmp"
    # Without `--forRelease` upstream packs the host platform package only.
    system "./node_modules/.bin/hereby", "typescript:pack"

    cd "built/npm/typescript" do
      # The `typescript` package only lists the platform package as an optional
      # dependency, so install the locally built one instead of the registry's.
      platform_package = Pathname.glob("../typescript-#{OS.kernel_name.downcase}-*.tgz")
      system "npm", "install", *std_npm_args, "--omit=optional", *platform_package
    end

    # Prefer the native executable over the Node launcher that wraps it.
    bin.install_symlink libexec.glob("lib/node_modules/@typescript/typescript-*/lib/tsc")
  end

  test do
    (testpath/"test.ts").write <<~TYPESCRIPT
      class Test {
        greet() {
          return "Hello, world!";
        }
      };
      var test = new Test();
      document.body.innerHTML = test.greet();
    TYPESCRIPT

    system bin/"tsc", "test.ts"
    assert_path_exists testpath/"test.js", "test.js was not generated"
    assert_match "document.body.innerHTML = test.greet();", (testpath/"test.js").read

    assert_match version.to_s, shell_output("#{bin}/tsc --version")
  end
end
