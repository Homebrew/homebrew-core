class Repo < Formula
  include Language::Python::Shebang

  desc "Repository tool for Android development"
  homepage "https://source.android.com/source/developing.html"
  url "https://gerrit.googlesource.com/git-repo.git",
      tag:      "v2.75",
      revision: "16f1a021f00cb62b8cc8b46e60b4a62060a37dac"
  license "Apache-2.0"
  version_scheme 1

  bottle do
    manifest_sha256 "b00567a2d51fab79eb0b86aff01411529fbb29de49b400c674dfd66fe1f17712"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf6c8ac1a0c1ede500f8c9929a1b5478dd33bd9c47794aad1393303fcd6e9143"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf6c8ac1a0c1ede500f8c9929a1b5478dd33bd9c47794aad1393303fcd6e9143"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf6c8ac1a0c1ede500f8c9929a1b5478dd33bd9c47794aad1393303fcd6e9143"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "88929fd49eadbc5aa567fab794ce45183e84a517c487d7f5e9b2bf0a845b81c1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "88929fd49eadbc5aa567fab794ce45183e84a517c487d7f5e9b2bf0a845b81c1"
  end

  uses_from_macos "python"

  deny_network_access!

  def install
    bin.install "repo"
    doc.install (buildpath/"docs").children

    # Use portable sed syntax so Bash completion works on both macOS and Linux.
    inreplace "completion.bash" do |s|
      s.gsub! "\\+", "\\{1,\\}"
      s.gsub! ";p}", ";p;}"
    end
    bash_completion.install "completion.bash" => "repo"
    zsh_completion.install "completion.zsh" => "_repo"
    man1.install Utils::Gzip.compress(*Dir["man/*.1"])

    rewrite_shebang detected_python_shebang(use_python_from_path: true), bin/"repo"
  end

  test do
    assert_match "usage:", shell_output("#{bin}/repo help 2>&1")
  end
end
