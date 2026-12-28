class Nuxi < Formula
  desc "Nuxt CLI (nuxi) for creating and managing Nuxt projects"
  homepage "https://github.com/nuxt/cli"
  url "https://registry.npmjs.org/nuxi/-/nuxi-4.2.0.tgz"
  sha256 "60618018064e74e46560b653130e8b416b35f66233835eb98e73d5b3dd91bc08"
  license "MIT"
  head "https://github.com/nuxt/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ad7d20e03e9218127c3a7d0f8c0c7da4f49f336e1df7939f47587a4c3efb2df2"
    sha256 cellar: :any_skip_relocation, all: "d6f0e2c85bc684d6a3fc95f0d032594d8714939e7ce144c19dd4f5cd7f706876"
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
