class Hilite < Formula
  desc "CLI tool that runs a command and highlights STDERR output"
  homepage "https://sourceforge.net/projects/hilite/"
  url "https://downloads.sourceforge.net/project/hilite/hilite/1.5/hilite.c"
  sha256 "e15bdff2605e8d23832d6828a62194ca26dedab691c9d75df2877468c2f6aaeb"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "01f22e518e4d5e2d38baf81d13433b17c2ca3c4a380d798bf7ed8bb9efe74079"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f66ee4fe3ae30c5c95657ec5601616e8cc2c1bddd2893b997ada3124ebe8353e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0e8bd163b7a96b2ef1a79a9d69861cd045c6ffa351dbbda07bf25ba31899d68"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3535152f7fa6b54957f00de4158dd790073c81737140ae90c16cbda8d37ba51"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "428126844c77fdfab8f4d4d007a3e5c2a743511b4005e71f91b74a4a162836d1"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "8d2fa393a2cd13f75d3793c7d543ae3fd5a053cdfdd82ac722015912618fa596"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "4f3e960b26ed8e81acab99dd342d1e2946b1ec8003fb99dd65b91add5af31c93"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "b4095517387a97c332c1acb88969995248ee95d2c29483e56ed7e47bbb8ca721"
    sha256 cellar: :any_skip_relocation, sonoma:            "1419bc243a91c8c7f71649cdeb80843940133dd48b0f26d475db261fd7af8571"
    sha256 cellar: :any_skip_relocation, ventura:           "5316dcf6b7f26ecf9a6149a3db6026a9b1c467f35af63e2dcd499f0262c3db52"
    sha256 cellar: :any_skip_relocation, monterey:          "5c5bf78c282a2858319b08bcfcc65af8be02431aeae83ac6654b32cc7c3bb605"
    sha256 cellar: :any_skip_relocation, big_sur:           "3f3139534dda449285ab33db2042a264bc553b7efa47ac86507b598c50a5a2d7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1da54468f24162b4804bcca235bce6c1320c722fd9d5c1dfde11e71885bde309"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "45f0c131886b8932ee87061c612877ff71fa38650e81340eab5694de95e6cb40"
  end

  deny_network_access!

  def install
    system ENV.cc, "hilite.c", "-o", "hilite", *ENV.cflags.to_s.split
    bin.install "hilite"
  end

  test do
    system bin/"hilite", "bash", "-c", "echo 'stderr in red' >&2"
  end
end
