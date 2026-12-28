class Dicebear < Formula
  desc "CLI for DiceBear - An avatar library for designers and developers"
  homepage "https://www.dicebear.com"
  url "https://registry.npmjs.org/dicebear/-/dicebear-11.2.1.tgz"
  sha256 "d0eaefeb91d395b15a111e7bc0cc28c6fa8f3afea64633d680ffbb745abc3e1f"
  license "MIT"

  bottle do
    manifest_sha256 "521d2f22454610900ecccf130323e716125c02ee8f88c661026105f9017b9f98"
    sha256 cellar: :any, arm64_golden_gate: "f0d09a0328c3cbab6bdc8028f15a82f7f1ebb477cfc4003f1b87b5dee0c7ecef"
    sha256 cellar: :any, arm64_tahoe:       "4d4c3d0c1e87c9226196dbdc9f6cfdf205ce64c4b4eacedc163e2b8a38dde21e"
    sha256 cellar: :any, arm64_sequoia:     "39bc6017a6cb24f6b992c605289b0cc2e1bc3e51c9f0e059124a5cbb09cb8ebd"
    sha256 cellar: :any, arm64_linux:       "13f5ab52af2f4bda095b762d59ce60824e61046f779281db36849d63047adfec"
    sha256 cellar: :any, x86_64_linux:      "9cac59257a54ebef9e52aa4b98dd6933135210bc64c12ea40de5be6875ebefa2"
  end

  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "node"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
  end

  # Resources needed to build sharp from source to avoid bundled vips
  # https://sharp.pixelplumbing.com/install/#building-from-source
  resource "node-addon-api" do
    url "https://registry.npmjs.org/node-addon-api/-/node-addon-api-8.9.2.tgz"
    sha256 "4cd65698541b19a33f798f1dc25c02c6ed1c9d7749b8824b1a1ccecdd197c8ea"

    livecheck do
      url :url
    end
  end

  resource "node-gyp" do
    url "https://registry.npmjs.org/node-gyp/-/node-gyp-13.2.0.tgz"
    sha256 "737c31b6a9f3ec5e422af22790e159d80ea5be91f2b199ed632c3dafc8b9885b"

    livecheck do
      url :url
    end
  end

  allow_network_access! :build

  def install
    ENV["SHARP_FORCE_GLOBAL_LIBVIPS"] = "1"
    system "npm", "install", *std_npm_args(ignore_scripts: false), *resources.map(&:cached_download)
    bin.install_symlink libexec.glob("bin/*")

    # Remove prebuilts which still get installed as optional dependencies
    node_modules = libexec/"lib/node_modules/dicebear/node_modules"
    rm_r(node_modules.glob("@img/sharp-*"))
    cd(node_modules/"sharp") { system "npm", "run", "build" }
  end

  test do
    output = shell_output("#{bin}/dicebear create avataaars --output avataaars-0.svg 2>&1")
    assert_match "Avataaars by Pablo Stanley", output
    assert_path_exists testpath/"avataaars-0.svg"

    assert_match version.to_s, shell_output("#{bin}/dicebear --version")

    require "utils/linkage"
    sharp = libexec.glob("lib/node_modules/dicebear/node_modules/sharp/src/build/Release/sharp-*.node").first
    libvips = formula_opt_lib("vips")/shared_library("libvips")
    assert sharp && Utils.binary_linked_to_library?(sharp, libvips),
           "No linkage with #{libvips.basename}! Sharp is likely using a prebuilt version."
  end
end
