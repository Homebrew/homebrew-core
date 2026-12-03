class Dicebear < Formula
  desc "CLI for DiceBear - An avatar library for designers and developers"
  homepage "https://www.dicebear.com"
  url "https://registry.npmjs.org/dicebear/-/dicebear-11.1.0.tgz"
  sha256 "dfe49d9fc6a2d628f39910343ed16eaed9d468b3cb2d2525889d6900aad3b707"
  license "MIT"

  bottle do
    manifest_sha256 "bd4886c94f0c529c9f42e7b693455203f5db5647377e888adc82a1300244cb7d"
    sha256 cellar: :any, arm64_golden_gate: "8239b7f1be3a4f11266ebff1c317d7fd33a96d32334235b27edba9f41bada728"
    sha256 cellar: :any, arm64_tahoe:       "8961e63f173b5ae263090f672c2c23f7bb2849a9c0d314a6ba4b2f238fb80479"
    sha256 cellar: :any, arm64_sequoia:     "cc7eb09c1901587450b414a83ebe7de5a80ea4c6ee77643d5445bf3080506fa5"
    sha256 cellar: :any, arm64_linux:       "553ab6ff7f8a0eaff1e211ab38bb2fb3ed631fcfe72958900f868daf5f08f6b4"
    sha256 cellar: :any, x86_64_linux:      "d89c4bb683f8daacbfee2866d3f87823c4ff03d536a9c6ae8950aee9c09bfb88"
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
