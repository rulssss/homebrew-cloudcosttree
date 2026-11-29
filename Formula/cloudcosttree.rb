class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a real, intentional non-SPDX (proprietary)
  # license, not a placeholder for "unknown."
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.29/cloudcosttree-darwin-arm64"
      sha256 "38321a3d0f4c9a264ec3cb096b35ba1628d4238895fccee7fc6519192e7476ae"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.29/cloudcosttree-darwin-amd64"
      sha256 "3e2961516f17fb6c6d6556292273160471826708c47c7578b39370961eac3f1c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.29/cloudcosttree-linux-arm64"
      sha256 "adf4c60780ca5383f9a00432998a8a64b61e2a7875af50233ab232a2a2a87448"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.29/cloudcosttree-linux-amd64"
      sha256 "c47becf38a59539e42d1427cfbc869677d0ec5396b7e975c1f5d184c8f2a2deb"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.29/prices.json"
    sha256 "d3f5b8de85d1dcdcaa131b7b7fbd23258a6917247c59dbab18666c76ed9be7fe"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
