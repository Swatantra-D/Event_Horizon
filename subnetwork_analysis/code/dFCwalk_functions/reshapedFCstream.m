function FCstr = reshapedFCstream(dFCstream)
% FUNCTION FCstr = reshapedFCstream(dFCstream)
% Reshapes 3D dFC stream to 2D format for speed calculations
% Input: dFCstream - 3D array (regions x regions x time)
% Output: FCstr - 2D array (vectorized FC x time)

% Use the Matrix2Vec function to convert 3D to 2D
FCstr = Matrix2Vec(dFCstream);

end
