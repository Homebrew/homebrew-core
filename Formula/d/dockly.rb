class Dockly < Formula
  desc "Immersive terminal interface for managing docker containers and services"
  homepage "https://lirantal.github.io/dockly/"
  url "https://registry.npmjs.org/dockly/-/dockly-3.24.13.tgz"
  sha256 "0f2ebb00d7f894c3b102cf3911554bea7a838b79be87a01fadf3fcda5cfb9a2c"
  license "MIT"

  bottle do
    manifest_sha256 "024ffdc49340d59bbfc587493502f2eef81110aeb2a9b2be8e13842659500247"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b60c73bb18d3cf43a16d8adc8d2aaebf4925104d1d625b1b378e8fa79913c163"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b60c73bb18d3cf43a16d8adc8d2aaebf4925104d1d625b1b378e8fa79913c163"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b60c73bb18d3cf43a16d8adc8d2aaebf4925104d1d625b1b378e8fa79913c163"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0b842b6b8c5ef2545acdf0d989347e7f2342f1615151453d4be267b0f9eb36be"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0b842b6b8c5ef2545acdf0d989347e7f2342f1615151453d4be267b0f9eb36be"
  end

  depends_on "node"

  on_linux do
    depends_on "xsel"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    clipboardy_fallbacks_dir = libexec/"lib/node_modules/#{name}/node_modules/clipboardy/fallbacks"
    rm_r(clipboardy_fallbacks_dir) # remove pre-built binaries
    if OS.linux?
      linux_dir = clipboardy_fallbacks_dir/"linux"
      linux_dir.mkpath
      # Replace the vendored pre-built xsel with one we build ourselves
      ln_sf (formula_opt_bin("xsel")/"xsel").relative_path_from(linux_dir), linux_dir
    end
  end

  test do
    expected = if OS.mac?
      "Error: connect ENOENT"
    else
      "Error: connect EACCES"
    end
    assert_match expected, shell_output("#{bin}/dockly 2>&1", 255)
    assert_match version.to_s, shell_output("#{bin}/dockly --version")
  end
end
