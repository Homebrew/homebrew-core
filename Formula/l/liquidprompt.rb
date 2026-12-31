class Liquidprompt < Formula
  desc "Adaptive prompt for bash and zsh shells"
  homepage "https://liquidprompt.readthedocs.io/en/stable/"
  url "https://github.com/liquidprompt/liquidprompt/archive/refs/tags/v2.3.1.tar.gz"
  sha256 "0d3361bfd5abfbe4ba0b1214c03d7798c09a9570683cccd342d59646b921e498"
  license "AGPL-3.0-or-later"
  head "https://github.com/liquidprompt/liquidprompt.git", branch: "master"

  bottle do
    manifest_sha256 "13b61a48a097d1b3b7f70b40d71a4bcaef4f758e950def8f735710ae4783a616"
    sha256 cellar: :any_skip_relocation, all: "e59271996d1f1a42080d7e1f083d3a6a2bf0b681ccef86c71ef91e53749472f8"
  end

  deny_network_access!

  def install
    share.install "liquidprompt"
  end

  def caveats
    <<~EOS
      Add the following lines to your bash or zsh config (e.g. ~/.bash_profile):
        if [ -f #{HOMEBREW_PREFIX}/share/liquidprompt ]; then
          . #{HOMEBREW_PREFIX}/share/liquidprompt
        fi

      If you'd like to reconfigure options, you may do so in ~/.liquidpromptrc.
    EOS
  end

  test do
    liquidprompt = "#{HOMEBREW_PREFIX}/share/liquidprompt"
    output = shell_output("/bin/bash -c '. #{liquidprompt} --no-activate; lp_theme --list'")
    assert_match "default\n", output
  end
end
