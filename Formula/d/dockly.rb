class Dockly < Formula
  desc "Immersive terminal interface for managing docker containers and services"
  homepage "https://lirantal.github.io/dockly/"
  url "https://registry.npmjs.org/dockly/-/dockly-3.24.12.tgz"
  sha256 "898b503e44774f8e617f3b2181476afe426a523bd7f3788862ded96d8cfc22da"
  license "MIT"

  bottle do
    manifest_sha256 "03e0dd87e1c08321802f7ed04e66861b45b914ea8b503cd9beaae61e00ceed26"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "52293361e5334c66fdd0836654dc05bb478e1e9356c7cb61775062a4fc9efe2a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52293361e5334c66fdd0836654dc05bb478e1e9356c7cb61775062a4fc9efe2a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52293361e5334c66fdd0836654dc05bb478e1e9356c7cb61775062a4fc9efe2a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ec05420b6948996ee231b3b60f0127f60ae80d20205347a7a9cffb6be883713"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3ec05420b6948996ee231b3b60f0127f60ae80d20205347a7a9cffb6be883713"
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
