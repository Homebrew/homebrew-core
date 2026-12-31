class Tmuxinator < Formula
  desc "Manage complex tmux sessions easily"
  homepage "https://github.com/tmuxinator/tmuxinator"
  url "https://github.com/tmuxinator/tmuxinator/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "3718bab230ce1b69077f75357043d9ac5c7391c2b630dfad00899481b4f5281d"
  license "MIT"
  head "https://github.com/tmuxinator/tmuxinator.git", branch: "master"

  bottle do
    manifest_sha256 "15f748fdfee1729d47786e2a53755175c4c6ee9b02f1b4da8dd371faceeeba40"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b85374ea83ab3d7108add8b66c861eadb2ca98ae2bf997e8ef0d2a7f12a12ec4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b85374ea83ab3d7108add8b66c861eadb2ca98ae2bf997e8ef0d2a7f12a12ec4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b85374ea83ab3d7108add8b66c861eadb2ca98ae2bf997e8ef0d2a7f12a12ec4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d47c9ae1235249688aae01368dc4261d5e1874cab155e1259beb90164bbc1104"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d47c9ae1235249688aae01368dc4261d5e1874cab155e1259beb90164bbc1104"
  end

  depends_on "ruby"
  depends_on "tmux"
  depends_on "tmuxinator-completion"

  resource "thor" do
    url "https://rubygems.org/downloads/thor-1.5.0.gem"
    sha256 "e3a9e55fe857e44859ce104a84675ab6e8cd59c650a49106a05f55f136425e73"
  end

  resource "erubi" do
    url "https://rubygems.org/downloads/erubi-1.13.1.gem"
    sha256 "a082103b0885dbc5ecf1172fede897f9ebdb745a4b97a5e8dc63953db1ee4ad9"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec
    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies",
             "--no-document", "--install-dir", libexec
    end

    system "gem", "build", "tmuxinator.gemspec"
    system "gem", "install", "--ignore-dependencies", "tmuxinator-#{version}.gem"
    bin.install libexec/"bin/tmuxinator"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    ENV["EDITOR"] = "true"

    version_output = shell_output("#{bin}/tmuxinator version")
    assert_match "tmuxinator #{version}", version_output

    commands = shell_output("#{bin}/tmuxinator commands")
    commands_list = %w[
      commands completions copy debug delete doctor
      edit help implode local list new open start stop
      stop_all version
    ]

    expected_commands = commands_list.join("\n")
    assert_match expected_commands, commands

    list_output = shell_output("#{bin}/tmuxinator list")
    assert_match "tmuxinator projects:", list_output

    system bin/"tmuxinator", "new", "test"
    list_output = shell_output("#{bin}/tmuxinator list")
    assert_equal "tmuxinator projects:\ntest\n", list_output
  end
end
