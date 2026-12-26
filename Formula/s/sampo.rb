class Sampo < Formula
  desc "Automate changelogs, versioning, and publishing"
  homepage "https://github.com/bruits/sampo"
  url "https://github.com/bruits/sampo/archive/refs/tags/cargo-sampo-v0.27.0.tar.gz"
  sha256 "6657ccdc01d8d4564d59f8056fe4ddd03427c4e835f3e32cdd35ebf57ab7d74c"
  license "MIT"

  livecheck do
    url :stable
    regex(/^cargo-sampo[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # The default `self-update` feature adds `sampo update`, which replaces the installed binary.
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "crates/sampo")
  end

  test do
    (testpath/"package.json").write <<~JSON
      {
        "name": "brewtest",
        "version": "0.1.0"
      }
    JSON

    system "git", "init", "--initial-branch=main"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "BrewTestBot@test.com"
    system "git", "commit", "--allow-empty", "-m", "Initial commit"

    system bin/"sampo", "init"
    system bin/"sampo", "add", "--package", "brewtest", "--bump", "minor", "--message", "Add a feature"
    # Homebrew CI sets GITHUB_REF_NAME to the PR merge ref, which Sampo would read as the branch
    ENV["SAMPO_RELEASE_BRANCH"] = "main"
    system bin/"sampo", "release"

    assert_match "0.2.0", JSON.parse((testpath/"package.json").read)["version"]
    assert_match "Add a feature", (testpath/"CHANGELOG.md").read

    assert_match version.to_s, shell_output("#{bin}/sampo --version")
  end
end
