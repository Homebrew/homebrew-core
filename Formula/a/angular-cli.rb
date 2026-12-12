class AngularCli < Formula
  desc "CLI tool for Angular"
  homepage "https://angular.dev/cli/"
  url "https://registry.npmjs.org/@angular/cli/-/cli-22.3.1.tgz"
  sha256 "9152785310cd2c311c58a5d23a84a7d84dc8b0296ae79a9663cd01509488138f"
  license "MIT"

  bottle do
    manifest_sha256 "25711cb7bc551442c3ec6330114387b354c85fb1ad87967204f0e8315a8d6f24"
    sha256 cellar: :any,                 arm64_golden_gate: "e45b6d2596f13da669bd7e37da845f372f6043d12d84beff60ee65389bff30de"
    sha256 cellar: :any,                 arm64_tahoe:       "b5a7ce9279e1fbd031ba520251772e91038b93a6ce510456d1d936aee53eb74d"
    sha256 cellar: :any,                 arm64_sequoia:     "e253600776c0b19d2f03070c6c3a4a95131e3500b3f4eba40389eea9c13b92d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b358b5b2486d8db0f7471fd15bd50d7d3d6287bc5a19db57548762c03d49f76d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "21ae870cfb681ddc7eb99ccf15e6487b2f3c01723f54350aae96029528dfc226"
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
