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
    manifest_sha256 "9cb36b217672a77afa5d0209f1da550bb76e42f15e8ca95837a5c0d1e1ff0b2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "470f605fe17553307fd39545f9966ad8be2a8e34f5f05b0e0262bb9e5a159713"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "470f605fe17553307fd39545f9966ad8be2a8e34f5f05b0e0262bb9e5a159713"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "470f605fe17553307fd39545f9966ad8be2a8e34f5f05b0e0262bb9e5a159713"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8f7a78a6bad897ac04acb2cf520f5743b8c501dae50898a9075f256844238ad7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8b46d60170f22d1a52b565f01509f594f450cd71b94342250e9f930e96fa8da6"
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
