function parseUploadBodyLimit(value) {
    const raw = String(value || '').trim();
    const match = raw.match(/^(\d+)([kKmMgG])?[bB]?$/);

    if (!match) {
        throw new Error(
            `Invalid UPLOAD_BODY_LIMIT: expected integer bytes or K/KB/M/MB/G/GB value, got "${raw}"`
        );
    }

    const amount = Number(match[1]);
    const unit = (match[2] || '').toUpperCase();

    if (!Number.isSafeInteger(amount)) {
        throw new Error(`Invalid UPLOAD_BODY_LIMIT: value is too large, got "${raw}"`);
    }

    const multipliers = {
        '': 1,
        K: 1024,
        M: 1024 * 1024,
        G: 1024 * 1024 * 1024,
    };
    const bytes = amount * multipliers[unit];

    if (!Number.isSafeInteger(bytes)) {
        throw new Error(`Invalid UPLOAD_BODY_LIMIT: byte value is too large, got "${raw}"`);
    }

    return bytes;
}

const uploadBodyLimit = $os.getenv('UPLOAD_BODY_LIMIT') || '20MB';
const uploadBodyLimitBytes = parseUploadBodyLimit(uploadBodyLimit);

routerUse($apis.bodyLimit(uploadBodyLimitBytes));
