import React, { useEffect } from 'react';

function SuccessMessage({ message, onClose }) {
  useEffect(() => {
    const timer = setTimeout(onClose, 5000);
    return () => clearTimeout(timer);
  }, [onClose]);

  return (
    <div className="bg-green-50 border-l-4 border-green-600 p-4 fade-in">
      <div className="flex items-start justify-between">
        <div className="flex items-start">
          <div className="text-green-600 text-xl mr-3">✓</div>
          <div>
            <p className="font-semibold text-green-800">Success</p>
            <p className="text-green-700 text-sm mt-1">{message}</p>
          </div>
        </div>
        <button
          onClick={onClose}
          className="text-green-600 hover:text-green-800 transition text-xl leading-none"
        >
          ✕
        </button>
      </div>
    </div>
  );
}

export default SuccessMessage;
