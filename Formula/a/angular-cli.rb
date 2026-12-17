class AngularCli < Formula
  desc "CLI tool for Angular"
  homepage "https://angular.dev/cli/"
  url "https://registry.npmjs.org/@angular/cli/-/cli-22.3.2.tgz"
  sha256 "a6e448d0db2a5f9c098a6e3ee6d89785fb6517af73dbcc272a101df8ae055de0"
  license "MIT"

  bottle do
    manifest_sha256 "6779528f25c82c2e8019c7a034917edc2a72599be9f06b373aea6cb2e30ec0de"
    sha256 cellar: :any,                 arm64_golden_gate: "4f7c4d84edcabe7535917b8c0fa392a9572e8590b957509c0b63e553c0de6c1b"
    sha256 cellar: :any,                 arm64_tahoe:       "90f7cebbd3b5fb403cbb99a9ec15acd1debd0840d0277c48a3d92fc9451d9f4d"
    sha256 cellar: :any,                 arm64_sequoia:     "317f48b3344411e5ef759869960c7eb9df4808cb2dc63d17f98830d5a44bdae9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5a7a9b01356d6a45846406536af5bb08a9872238b3731acaae397ed8558e3291"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "965764de1dedb8f9f65c08a3ec8e93d582028dc2569e7c2463cd9a420cf8636f"
  end

  depends_on "node"

  on_macos do
    depends_on "rust" => :build

    # Rebuild the prebuilt `oxc-parser` binding as it lacks header space for relocation
    resource "oxc" do
      url "https://github.com/oxc-project/oxc/archive/refs/tags/crates_v0.158.0.tar.gz"
      sha256 "c26aeb000af3ab57bd65b237a857444f4b0d955a5df7bd06a3356e4f62e51e66"

      livecheck do
        url "https://registry.npmjs.org/@schematics/angular/latest"
        strategy :json do |json|
          json.dig("dependencies", "oxc-parser")
        end
      end
    end
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    return unless OS.mac?

    node_modules = libexec/"lib/node_modules/@angular/cli/node_modules"
    oxc_parser_version = JSON.parse((node_modules/"oxc-parser/package.json").read)["version"]
    odie "Update `oxc` resource to #{oxc_parser_version}!" if resource("oxc").version.to_s != oxc_parser_version

    resource("oxc").stage do
      system "cargo", "build", "--lib", "--locked", "--release", "--package", "oxc_parser_napi"
      arch = Hardware::CPU.arm? ? "arm64" : "x64"
      cp "target/release/liboxc_parser_napi.dylib",
         node_modules/"@oxc-parser/binding-darwin-#{arch}/parser.darwin-#{arch}.node"
    end
  end

  test do
    system bin/"ng", "new", "angular-homebrew-test", "--skip-install"
    assert_path_exists testpath/"angular-homebrew-test/package.json", "Project was not created"
  end
end
