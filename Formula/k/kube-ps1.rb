class KubePs1 < Formula
  desc "Kubernetes prompt info for bash and zsh"
  homepage "https://github.com/jonmosco/kube-ps1"
  url "https://github.com/jonmosco/kube-ps1/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "7162147ffd552ba494459073765d8bc9930d5286dec752112fbb6c2a7fb7af1b"
  license "Apache-2.0"
  head "https://github.com/jonmosco/kube-ps1.git", branch: "master"

  bottle do
    manifest_sha256 "03d473abb5cce9f7a6016ddaa1d93e4d286c82e2061d2672763eadad61f6a1a0"
    sha256 cellar: :any_skip_relocation, all: "533c392a370c9589c406604f13e1c86b326dfe945213bc2a63a12837655c0f7a"
  end

  depends_on "kubernetes-cli"

  uses_from_macos "zsh" => :test

  deny_network_access!

  def install
    share.install "kube-ps1.sh"
  end

  def caveats
    <<~EOS
      Make sure kube-ps1 is loaded from your ~/.zshrc and/or ~/.bashrc:
        source "#{opt_share}/kube-ps1.sh"
        PS1='$(kube_ps1)'$PS1
    EOS
  end

  test do
    ENV["LC_CTYPE"] = "en_CA.UTF-8"
    assert_equal "bash", shell_output("bash -c '. #{opt_share}/kube-ps1.sh && echo $(_kube_ps1_shell_type)'").chomp
    assert_match "zsh", shell_output("zsh -c '. #{opt_share}/kube-ps1.sh && echo $(_kube_ps1_shell_type)'").chomp
  end
end
