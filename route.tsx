import { createFrames } from "@frames.js/vercel";

const frames = createFrames();

export const GET = frames(async (ctx) => {
  const fid = ctx.message?.requesterFid || 0;

  return {
    image: `${process.env.NEXT_PUBLIC_BASE_URL}/api/preview?fid=${fid}`,
    buttons: [
      {
        action: "post",
        target: `${process.env.NEXT_PUBLIC_BASE_URL}/api/mint`,
        label: "Mint NFT",
      },
    ],
  };
});
