class Dicebear < Formula
  desc "CLI for DiceBear - An avatar library for designers and developers"
  homepage "https://www.dicebear.com"
  url "https://registry.npmjs.org/dicebear/-/dicebear-11.2.0.tgz"
  sha256 "4fc85afa9c0b25783e4a6e236ffb7c15abf72b1d03f893a81d9ebea432bf1ee7"
  license "MIT"

  bottle do
    manifest_sha256 "6ca399b7e8fbc81c4a7d9a2d22a778a9dd22015b4bc7348275046369d033cbb6"
    sha256 cellar: :any, arm64_golden_gate: "5fd4eee47eba7232945c5201a72b2682e31e37bc367e841c9afe8def1820e378"
    sha256 cellar: :any, arm64_tahoe:       "d1e420f339b620b5fe373a3be9b53b2d169d4bb7aee8b211fdb20156aaf66851"
    sha256 cellar: :any, arm64_sequoia:     "1706dbe5fb5fc259aa9908f796136bf406e9cd57512f08ee13cfcac4a9d5b04e"
    sha256 cellar: :any, arm64_linux:       "5657b91173fa024b657c69c04828aa2d7e9790022555011fdf3f7e5bc3a51cb2"
    sha256 cellar: :any, x86_64_linux:      "7d87add58e623da652af8bd2aa17f335799010fb5afc999d90dd2c5958a5148e"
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
    url "https://registry.npmjs.org/node-gyp/-/node-gyp-13.1.0.tgz"
    sha256 "15663ca4944844139023390f057e86f1897d855959ea7e96f151d4873be8c71f"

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
