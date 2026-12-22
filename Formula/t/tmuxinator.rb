class Tmuxinator < Formula
  desc "Manage complex tmux sessions easily"
  homepage "https://github.com/tmuxinator/tmuxinator"
  url "https://github.com/tmuxinator/tmuxinator/archive/refs/tags/v3.4.3.tar.gz"
  sha256 "b96f1824ac05e9f7f21cdd01415257123cf47427d1ab6d3bbdd3a3ace6b0e804"
  license "MIT"
  head "https://github.com/tmuxinator/tmuxinator.git", branch: "master"

  bottle do
    manifest_sha256 "c1a65fe212596b37b3eaa4dcca754de6c6884d80850e1eaa4b62bec71606b1ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "85d25a33c68873fdd2b91a2b2a9e18963fe1a028e92560278b374b1450359038"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "85d25a33c68873fdd2b91a2b2a9e18963fe1a028e92560278b374b1450359038"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "85d25a33c68873fdd2b91a2b2a9e18963fe1a028e92560278b374b1450359038"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4ec0f837c19c7f0d8909235f7673c885a40858da04a52928400fad2bdacedea6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4ec0f837c19c7f0d8909235f7673c885a40858da04a52928400fad2bdacedea6"
  end

  depends_on "ruby"
  depends_on "tmux"
  depends_on "tmuxinator-completion"

  resource "thor" do
    url "https://rubygems.org/downloads/thor-1.4.0.gem"
    sha256 "8763e822ccb0f1d7bee88cde131b19a65606657b847cc7b7b4b82e772bcd8a3d"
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
