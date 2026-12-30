class Shadcn < Formula
  desc "CLI for adding components to your project"
  homepage "https://ui.shadcn.com"
  url "https://registry.npmjs.org/shadcn/-/shadcn-4.24.1.tgz"
  sha256 "bde8515cf0a1c5f3127075f9d54ec880d66390764aa99ef6f6c8ece9ceaf80fd"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "d4dd88cfc0a3d2056a51e5f98a37fd80e52ed153c09da872af76deb8d7813037"
    sha256 cellar: :any_skip_relocation, all: "1e195d777890216c453aa8a7a9af0473176bccc580477b6a5de370556f87be5e"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build an `:all` bottle
    inreplace libexec/"lib/node_modules/shadcn/node_modules/systeminformation/lib/osinfo.js",
              "/opt/homebrew", HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shadcn --version")

    pipe_output = pipe_output("#{bin}/shadcn init -d 2>&1", "brew\n")
    assert_match "Project initialization completed.", pipe_output
    assert_path_exists "#{testpath}/brew/components.json"
  end
end
