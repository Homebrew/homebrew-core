class Nuxi < Formula
  desc "Nuxt CLI (nuxi) for creating and managing Nuxt projects"
  homepage "https://github.com/nuxt/cli"
  url "https://registry.npmjs.org/nuxi/-/nuxi-4.1.1.tgz"
  sha256 "3174b23f5f8a339eac459c1a573465b2919a4331313919592df2692ddddeb934"
  license "MIT"
  head "https://github.com/nuxt/cli.git", branch: "main"

  bottle do
    manifest_sha256 "64ad0fee9a8662756ee3d456e9c85f5d0a06eca6bd32f14a6995aff0ff007868"
    sha256 cellar: :any_skip_relocation, all: "2b1c2883f6ce3edd5b05e1cb2dd3d5c974271673653e0fefeabf80c7f646a663"
  end

  depends_on "node"

  allow_network_access! :test

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # Both aliases should be present and report the same version
    assert_match version.to_s, shell_output("#{bin}/nuxi --version")
    assert_match version.to_s, shell_output("#{bin}/nuxt --version")

    # Perform a minimal project initialization in the temporary testpath
    ENV["CI"] = "1"
    target = testpath/"nuxi-tmp"
    output = shell_output(
      "#{bin}/nuxt init . --cwd #{target} -f --template=minimal --gitInit --packageManager=npm --preferOffline",
    )
    assert_predicate target, :directory?
    assert_predicate target/".git", :directory?
    assert_path_exists target/"package.json"
    assert_match "npm run dev", output
  end
end
